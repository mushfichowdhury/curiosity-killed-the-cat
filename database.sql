-- The database behind "Faster than 84% of players" and the chart of times (Supabase project: curiosity-killed-the-cat).
-- Already applied. Kept here so it can be rebuilt.
create table public.results (
  case_key text not null check (case_key ~ '^[a-z0-9-]{1,20}$'),
  player uuid not null,
  lives smallint not null check (lives between 1 and 9),
  secs integer not null check (secs between 0 and 86400),
  wrong smallint not null check (wrong between 0 and 99),
  accused smallint check (accused between 0 and 9), -- which suspect they accused first; 0 is the first on the case list
  created_at timestamptz not null default now(),
  primary key (case_key, player)
);
comment on table public.results is 'One row per player per case: their first result. Players are random ids made by the browser. No direct access; the game goes through submit_result.';
create index results_time on public.results (case_key, secs);
alter table public.results enable row level security;
revoke all on public.results from public, anon, authenticated;

-- Saves a first result (later ones for the same case are ignored) and says how its time compares.
-- secs already includes 30 seconds for each wrong accusation.
-- bins: how many players finished in each half minute, 0:00-0:29 up to 4:30 and over.
-- accused: how many players accused each suspect first.
create function public.submit_result(p_case text, p_player uuid, p_lives int, p_secs int, p_wrong int, p_accused int default null)
returns json language plpgsql security definer set search_path = '' as $$
declare me public.results; n int; faster int; slower int; mid int; b json; a json;
begin
  insert into public.results (case_key, player, lives, secs, wrong, accused)
  values (p_case, p_player, p_lives, least(p_secs, 86400), least(p_wrong, 99), p_accused)
  on conflict (case_key, player) do nothing;
  select * into me from public.results where case_key = p_case and player = p_player;
  select count(*), count(*) filter (where secs < me.secs), count(*) filter (where secs > me.secs),
         percentile_disc(0.5) within group (order by secs)
    into n, faster, slower, mid from public.results where case_key = p_case;
  select json_agg(c order by i) into b from (
    select i, (select count(*) from public.results r where r.case_key = p_case and least(r.secs / 30, 9) = i) as c
    from generate_series(0, 9) i) x;
  select json_agg(c order by i) into a from (
    select i, (select count(*) from public.results r where r.case_key = p_case and r.accused = i) as c
    from generate_series(0, 3) i) y;
  return json_build_object('players', n, 'rank', faster + 1, 'beat', case when n > 1 then floor(100.0 * slower / (n - 1)) end,
                           'secs', me.secs, 'mid', mid, 'bins', b, 'accused', a);
end $$;
revoke all on function public.submit_result(text, uuid, int, int, int, int) from public;
grant execute on function public.submit_result(text, uuid, int, int, int, int) to anon, authenticated;
