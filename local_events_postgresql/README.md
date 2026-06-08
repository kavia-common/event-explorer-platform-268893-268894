# local_events_postgresql

Minimal PostgreSQL schema + deterministic initialization/migrations for the Local Events app.

## What this provides

- Core tables:
  - `users`
  - `events`
  - `rsvps`
  - `comments`
- Deterministic initialization:
  - All DDL is idempotent (`CREATE ... IF NOT EXISTS`, safe `DO $$ ... $$` blocks).
  - A simple migrations table tracks applied migrations.

## How migrations work

- SQL migrations live under: `migrations/`
- `migrations/_init.sql` creates the `schema_migrations` table.
- `init/001_init.sql` is the canonical “baseline schema” migration.
- `init/init.sql` runs `_init.sql` then applies known migrations in order (currently only `001_init.sql`).

This is designed to work well in preview/CI environments where the DB may start empty often.

## Applying schema

Typical Postgres mechanisms that can execute `init/init.sql`:
- Docker official postgres image: mount `init/init.sql` into `/docker-entrypoint-initdb.d/`
- CI pipeline: `psql "$DATABASE_URL" -f init/init.sql`

Environment variables are intentionally not hard-coded here; the orchestrator/runtime is expected to provide a Postgres connection string as appropriate for the deployment environment.
