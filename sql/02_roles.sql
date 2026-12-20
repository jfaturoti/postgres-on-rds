-- Run as the master user (postgres), after sql/03_sample_schema.sql.
-- Creates two least-privilege login roles. Safe to run again.
-- Set passwords interactively afterwards, so they never land in a file:
--   \password lab_reader
--   \password app_user

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'lab_reader') THEN
    CREATE ROLE lab_reader LOGIN;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'app_user') THEN
    CREATE ROLE app_user LOGIN;
  END IF;
END
$$;

-- Database level
GRANT CONNECT ON DATABASE postgres TO lab_reader, app_user;

-- Schema and table level (the lab schema comes from 03_sample_schema.sql)
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'lab') THEN
    GRANT USAGE ON SCHEMA lab TO lab_reader, app_user;
    GRANT SELECT ON ALL TABLES IN SCHEMA lab TO lab_reader;
    GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA lab TO app_user;
    GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA lab TO app_user;
  ELSE
    RAISE NOTICE 'schema lab not found: run sql/03_sample_schema.sql first, then rerun this file';
  END IF;
END
$$;
