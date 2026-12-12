#!/usr/bin/env bash
set -euo pipefail
: "${PUBLISH_PASS:?set PUBLISH_PASS}"
: "${TUNNEL_KEY:?set TUNNEL_KEY}"

# The key is used inside the Caddy route, so keep it to simple characters.
case "$TUNNEL_KEY" in
  *[!A-Za-z0-9_-]*)
    echo "TUNNEL_KEY must contain only letters, digits, '_' or '-'." >&2
    exit 1
    ;;
esac

MTX_AUTHINTERNALUSERS_0_PASS="$PUBLISH_PASS" mediamtx /app/mediamtx.yml &

wstunnel server ws://127.0.0.1:8081 \
  --restrict-to 127.0.0.1:1935 \
  --restrict-to 127.0.0.1:8554 \
  --restrict-http-upgrade-path-prefix "$TUNNEL_KEY" &

caddy run --config /app/Caddyfile --adapter caddyfile &

# Temporary diagnostic for the publish tunnel.
bash /app/selftest.sh &

# If any process dies, exit so Render restarts the container.
wait -n
exit 1
