#!/usr/bin/env bash
# Connect to the RDS instance with TLS. Reads PGHOST, PGPORT, PGUSER, PGDATABASE from the environment.
# The password is prompted for, so it never lands in a file or shell history.
set -euo pipefail
: "${PGHOST:?set PGHOST (see .env.example)}"
: "${PGPORT:=5432}" "${PGUSER:=postgres}" "${PGDATABASE:=postgres}"
exec psql "host=$PGHOST port=$PGPORT dbname=$PGDATABASE user=$PGUSER sslmode=require"
