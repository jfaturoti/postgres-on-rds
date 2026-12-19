#!/usr/bin/env bash
# Pre-check before psql: is the endpoint resolvable, and does port 5432 accept TCP connections?
# Reads PGHOST and PGPORT from the environment (see .env.example).
# Exit 0 if both checks pass, 1 if DNS fails, 2 if the port is unreachable.
set -uo pipefail
: "${PGHOST:?set PGHOST (see .env.example)}"
: "${PGPORT:=5432}"

echo "1/2 DNS: resolving $PGHOST"
if command -v nslookup >/dev/null 2>&1; then
  if ! nslookup "$PGHOST" >/tmp/chk_dns.$$ 2>&1; then
    cat /tmp/chk_dns.$$; rm -f /tmp/chk_dns.$$
    echo "FAIL: DNS did not resolve. Check the endpoint in .env (copy it from the RDS console)." >&2
    exit 1
  fi
  rm -f /tmp/chk_dns.$$
elif ! getent hosts "$PGHOST" >/dev/null; then
  echo "FAIL: DNS did not resolve. Check the endpoint in .env." >&2
  exit 1
fi
echo "OK: endpoint resolves"

echo "2/2 TCP: connecting to $PGHOST:$PGPORT"
if command -v pg_isready >/dev/null 2>&1; then
  if pg_isready -h "$PGHOST" -p "$PGPORT" -t 5; then
    echo "OK: PostgreSQL is accepting connections"
    exit 0
  fi
  echo "FAIL: no PostgreSQL response on $PGHOST:$PGPORT. Check the security group (5432 from your IP) and that the instance is Available." >&2
  exit 2
fi
if timeout 5 bash -c "exec 3<>/dev/tcp/$PGHOST/$PGPORT" 2>/dev/null; then
  echo "OK: TCP port $PGPORT is open"
  exit 0
fi
echo "FAIL: cannot open TCP to $PGHOST:$PGPORT. Check the security group (5432 from your IP) and that the instance is Available." >&2
exit 2
