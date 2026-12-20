# Changes in this revision

- Swapped steps 6 and 7 in the README so the schema is created before the roles that are granted on it.
- `lab_reader` was created `NOLOGIN`, but the README told you to set its password. It is now a login role.
- `sql/02_roles.sql` is now safe to run again, and prints a notice if the `lab` schema is missing.
- `sql/99_cleanup.sql` no longer fails when the roles have already been removed.
