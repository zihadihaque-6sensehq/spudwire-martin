#!/bin/sh
set -eu

if [ -z "${MARTIN_DATABASE_URL:-}" ]; then
  echo "MARTIN_DATABASE_URL is required"
  exit 1
fi

# Martin rejects ?schema=... in libpq URLs; trim query string if present.
MARTIN_DATABASE_URL="$(echo "$MARTIN_DATABASE_URL" | sed 's/?.*//')"

# Docker Desktop may resolve host.docker.internal to IPv6 first.
# Replace with IPv4 from /etc/hosts to avoid "Network unreachable" errors.
H=""
while read -r a b rest; do
  [ "$b" = "host.docker.internal" ] || continue
  case "$a" in *.*.*.*) H=$a; break ;; esac
done < /etc/hosts

if [ -n "$H" ] && echo "$MARTIN_DATABASE_URL" | grep -q "host.docker.internal"; then
  MARTIN_DATABASE_URL="$(echo "$MARTIN_DATABASE_URL" | sed "s/host\.docker\.internal/$H/g")"
fi

export MARTIN_DATABASE_URL

MARTIN_CONFIG_FILE="${MARTIN_CONFIG_FILE:-/config/martin.yaml}"
MARTIN_LISTEN="${MARTIN_LISTEN:-0.0.0.0:3001}"

exec /usr/local/bin/martin --config "$MARTIN_CONFIG_FILE" --listen-addresses "$MARTIN_LISTEN"
