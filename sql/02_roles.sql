-- Run as the master user (postgres). Creates least-privilege roles.
-- Set passwords interactively afterwards, so they never land in a file:
--   \password lab_reader
--   \password app_user

CREATE ROLE lab_reader NOLOGIN;
CREATE ROLE app_user LOGIN;

-- Database level
GRANT CONNECT ON DATABASE postgres TO lab_reader, app_user;

-- Schema level (created in 03_sample_schema.sql; re-run this file after that script)
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'lab') THEN
    GRANT USAGE ON SCHEMA lab TO lab_reader, app_user;
    -- Table level
    GRANT SELECT ON ALL TABLES IN SCHEMA lab TO lab_reader;
    GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA lab TO app_user;
    GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA lab TO app_user;
  END IF;
END
$$;
