-- Deterministic DB initialization entrypoint.
-- This file is safe to run multiple times.
--
-- Intended usage:
--   psql "$DATABASE_URL" -f init/init.sql
-- or mounted into docker-entrypoint-initdb.d/ for the official postgres image.

\set ON_ERROR_STOP on

BEGIN;

-- Ensure migrations tracking exists.
\i migrations/_init.sql

-- Apply baseline schema migration(s) in order.
\i migrations/001_init.sql

COMMIT;
