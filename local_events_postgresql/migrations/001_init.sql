-- Migration: 001_init
-- Core schema for simple local events app.
-- Safe & deterministic: uses IF NOT EXISTS and conditional constraint creation.
--
-- Entities:
--  - users
--  - events
--  - rsvps (unique per user/event)
--  - comments

\set ON_ERROR_STOP on

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM schema_migrations WHERE version = '001_init') THEN

    -- We use pgcrypto for gen_random_uuid()
    CREATE EXTENSION IF NOT EXISTS pgcrypto;

    -- USERS
    CREATE TABLE IF NOT EXISTS users (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      display_name TEXT NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
      updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
    );

    -- EVENTS
    CREATE TABLE IF NOT EXISTS events (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      title TEXT NOT NULL,
      description TEXT NULL,
      location_name TEXT NULL,
      starts_at TIMESTAMPTZ NOT NULL,
      ends_at TIMESTAMPTZ NULL,
      category TEXT NULL,

      -- "created_by" in API is a user id in our DB.
      created_by UUID NULL REFERENCES users(id) ON DELETE SET NULL,

      created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
      updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
    );

    -- Basic helpful indexes for filtering/sorting feeds
    CREATE INDEX IF NOT EXISTS idx_events_starts_at ON events (starts_at);
    CREATE INDEX IF NOT EXISTS idx_events_category ON events (category);
    CREATE INDEX IF NOT EXISTS idx_events_created_by ON events (created_by);

    -- RSVPS
    -- Status matches frontend client: "going" | "not_going"
    CREATE TABLE IF NOT EXISTS rsvps (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
      user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      status TEXT NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
      updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
    );

    -- Enforce one RSVP per user per event
    IF NOT EXISTS (
      SELECT 1
      FROM pg_constraint
      WHERE conname = 'uq_rsvps_event_user'
    ) THEN
      ALTER TABLE rsvps
      ADD CONSTRAINT uq_rsvps_event_user UNIQUE (event_id, user_id);
    END IF;

    CREATE INDEX IF NOT EXISTS idx_rsvps_event_id ON rsvps (event_id);
    CREATE INDEX IF NOT EXISTS idx_rsvps_user_id ON rsvps (user_id);

    -- COMMENTS
    CREATE TABLE IF NOT EXISTS comments (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,

      -- "created_by" in API is a user id in our DB.
      created_by UUID NULL REFERENCES users(id) ON DELETE SET NULL,

      body TEXT NOT NULL,
      created_at TIMESTAMPTZ NOT NULL DEFAULT now()
    );

    CREATE INDEX IF NOT EXISTS idx_comments_event_id_created_at ON comments (event_id, created_at);

    -- Track migration application
    INSERT INTO schema_migrations (version) VALUES ('001_init');

  END IF;
END $$;
