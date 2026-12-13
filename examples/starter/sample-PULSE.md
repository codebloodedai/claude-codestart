# Pulse: Sunday 2026-12-13 13:31 CST

_Current state, rebuilt at session start. Trust it over older context for anything time-sensitive._

## Who I am

Backend developer on a small team. I work mostly in TypeScript and Postgres.
Prefer small PRs, tests before refactors, and plain explanations over jargon.

## Current focus

- [ ] Finish the rate-limiter PR and get it reviewed
- [ ] Fix the flaky login test in CI
- [ ] Draft the migration plan for the orders table

## Today's note (2026-12-13)

- Standup: payments team needs the orders migration plan by Thursday
- Rate limiter: token bucket works locally, needs load test

## Note 2026-12-12

- Paired with Sam on the login test; flake is a race in session setup

## Repos

- **my-app** on `feat/rate-limit`: 3 uncommitted, last commit a1b2c3d add token bucket (2 hours ago)

## GitHub

- PR acme/my-app: [Add rate limiting to public API](https://github.com/acme/my-app/pull/42)
- Issue acme/my-app: [Login test flaky on CI](https://github.com/acme/my-app/issues/57)

## Knowledge base map

- [Projects](projects/): one note per active project
- [Runbooks](runbooks/): deploy, rollback, on-call
- [Decisions](decisions/): dated architecture decisions
