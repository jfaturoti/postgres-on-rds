-- Removes lab objects. Does not delete the RDS instance itself (see scripts/delete_instance.sh).
-- Safe to run more than once.
DROP SCHEMA IF EXISTS lab CASCADE;

DO $$
DECLARE
  r text;
BEGIN
  FOREACH r IN ARRAY ARRAY['app_user', 'lab_reader'] LOOP
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = r) THEN
      EXECUTE format('REVOKE CONNECT ON DATABASE postgres FROM %I', r);
      EXECUTE format('DROP ROLE %I', r);
    END IF;
  END LOOP;
END
$$;
