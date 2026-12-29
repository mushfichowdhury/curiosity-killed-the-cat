# Future improvements

Unticked items aren't built yet. The game works fine as a single page for now, so pick these up when they're needed.

**Decided:** this is a browser game only. There will never be an app.

## Before launch

- [ ] Delete the "Skip case" button (search `index.html` for `TODO remove before launch`)

## Daily play

- [ ] **A new case every day.** Everyone gets the same case on the same date. Decide which time zone the day rolls over in.
- [ ] **Easy Monday to hard Sunday,** with a special victory for solving all seven. The weekly score is lives saved out of 63.
- [ ] **Move the cases into their own file,** so adding one doesn't touch the game code.
- [ ] **Check every new case automatically** before it goes in: exactly one solution, and no clue that can be ignored.
- [ ] **Streaks and past cases.** Replaying an old case shouldn't extend a streak.

## Competing

- [ ] **Shared leaderboard,** ranked by lives left, then time. Needs a database. Supabase would cover it.
- [ ] **Friends leaderboard** with an invite link.
- [ ] **Check scores on a server.** The answers and scoring are in the page today, so anyone reading the code can find the killer or fake a score. For a public leaderboard, the server should hold the answer, time the case and work out the score.
- [x] **Close the reload loophole.** Done: the clock runs from when a case is first opened, even if the page is reloaded or closed.
- [ ] **Stop second attempts.** A private window or cleared browser data still gives someone a fresh first try. Only a server with sign-in can really stop that.

## Accounts

- [ ] **Keep it playable without signing in.** Give each guest a random player ID and save their progress in the browser.
- [ ] **Optional sign-in,** only for keeping scores across devices. Supabase can do this too.

## Look and feel

- [ ] Sirius's face as the browser tab and home screen icon
- [ ] One fixed yarn color per suspect
- [ ] A real video of the how-to-play demo, for sharing

## Later

- [ ] **Multiplayer:** race friends on the same case
- [ ] **Extra case packs** or ads, if it ever needs to pay for itself

## Reference: how Krillion is built

Looked up on 29 December 2026 from krillion.io's site code, [privacy policy](https://krillion.io/privacy) and [FAQ](https://krillion.io/faq). It is made by one person. krillion.me appears to be a copycat.

| Part | Krillion uses | What this game would need |
|---|---|---|
| Pages | Next.js, React, Tailwind | The single page is enough for now |
| Hosting | Vercel | GitHub Pages, until there is server code |
| Database | Neon (Postgres) | Supabase, for the leaderboard |
| Sign-in | Google through Firebase, optional | Supabase, optional |
| Multiplayer | Cloudflare | Only if multiplayer happens |
| Money | Stripe for purchases, Mediavine for ads | Nothing yet |

Krillion needs a server from the start because it checks typed answers against huge lists. This game has a few fixed tiles, so it only needs one for fair public scores.
