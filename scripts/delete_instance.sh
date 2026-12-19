#!/usr/bin/env bash
# Deletes the RDS instance. Refuses to run unless CONFIRM_DELETE matches the identifier.
# Usage: CONFIRM_DELETE=awspgdb DB_IDENTIFIER=awspgdb ./scripts/delete_instance.sh
set -euo pipefail
: "${DB_IDENTIFIER:=awspgdb}" "${AWS_REGION:=us-east-1}"
if [[ "${CONFIRM_DELETE:-}" != "$DB_IDENTIFIER" ]]; then
  echo "not deleting: set CONFIRM_DELETE=$DB_IDENTIFIER to confirm" >&2
  exit 1
fi
aws rds delete-db-instance --region "$AWS_REGION" --db-instance-identifier "$DB_IDENTIFIER" \
  --skip-final-snapshot --delete-automated-backups
echo "deletion started for $DB_IDENTIFIER"
