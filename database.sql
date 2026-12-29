-- The database behind "Better than 80% of players" (Supabase project: curiosity-killed-the-cat).
-- Already applied. Kept here so it can be rebuilt.
create table public.results (
  case_key text not null check (case_key ~ '^[a-z0-9-]{1,20}$'),
  player uuid not null,
  lives smallint not null check (lives between 1 and 9),
  secs integer not null check (secs between 0 and 86400),
  wrong smallint not null check (wrong between 0 and 99),
  created_at timestamptz not null default now(),
  primary key (case_key, player)
);
comment on table public.results is 'One row per player per case: their first result. Players are random ids made by the browser. No direct access; the game goes through submit_result.';
create index results_rank on public.results (case_key, lives desc, secs);
alter table public.results enable row level security;
revoke all on public.results from public, anon, authenticated;

-- Saves a first result (later ones for the same case are ignored) and says where it ranks.
-- More lives is better; equal lives are split by time.
create function public.submit_result(p_case text, p_player uuid, p_lives int, p_secs int, p_wrong int)
returns json language plpgsql security definer set search_path = '' as $$
declare me public.results; n int; better int; worse int;
begin
  insert into public.results (case_key, player, lives, secs, wrong)
  values (p_case, p_player, p_lives, least(p_secs, 86400), least(p_wrong, 99))
  on conflict (case_key, player) do nothing;
  select * into me from public.results where case_key = p_case and player = p_player;
  select count(*),
         count(*) filter (where lives > me.lives or (lives = me.lives and secs < me.secs)),
         count(*) filter (where lives < me.lives or (lives = me.lives and secs > me.secs))
    into n, better, worse from public.results where case_key = p_case;
  return json_build_object('players', n, 'rank', better + 1, 'beat', case when n > 1 then floor(100.0 * worse / (n - 1)) end);
end $$;
revoke all on function public.submit_result(text, uuid, int, int, int) from public;
grant execute on function public.submit_result(text, uuid, int, int, int) to anon, authenticated;
