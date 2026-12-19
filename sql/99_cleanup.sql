-- Removes lab objects. Does not delete the RDS instance itself (see scripts/delete_instance.sh).
-- Revoke grants before dropping roles: a role with privileges cannot be dropped.
REVOKE CONNECT ON DATABASE postgres FROM app_user, lab_reader;
DROP SCHEMA IF EXISTS lab CASCADE;
DROP ROLE IF EXISTS app_user;
DROP ROLE IF EXISTS lab_reader;
