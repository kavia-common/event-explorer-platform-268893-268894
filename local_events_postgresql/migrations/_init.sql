-- Creates the schema_migrations table if it doesn't exist.
-- This table is used to track which migrations have been applied.
-- Safe to run multiple times.

CREATE TABLE IF NOT EXISTS schema_migrations (
  version TEXT PRIMARY KEY,
  applied_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
