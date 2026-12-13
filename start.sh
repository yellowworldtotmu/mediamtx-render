#!/usr/bin/env bash
set -euo pipefail
: "${PUBLISH_PASS:?set PUBLISH_PASS}"
: "${TUNNEL_KEY:?set TUNNEL_KEY}"

# The key is used as the Chisel password, so keep it to simple characters.
case "$TUNNEL_KEY" in
  *[!A-Za-z0-9_-]*)
    echo "TUNNEL_KEY must contain only letters, digits, '_' or '-'." >&2
    exit 1
    ;;
esac

MTX_AUTHINTERNALUSERS_0_PASS="$PUBLISH_PASS" mediamtx /app/mediamtx.yml &

# Chisel listens on localhost only. Caddy exposes it at /tunnel.
# The auth file limits each login to the MediaMTX RTMP and RTSP ports.
# Temporary test login: removed after the tunnel test.
CHISEL_USERS=/tmp/chisel-users.json
cat > "$CHISEL_USERS" <<'EOF'
{"tunnel:__TUNNEL_KEY__":["^127\\.0\\.0\\.1:1935$","^127\\.0\\.0\\.1:8554$"],"test:test-7f3a9c2d":["^127\\.0\\.0\\.1:1935$","^127\\.0\\.0\\.1:8554$"]}
EOF
sed -i "s/__TUNNEL_KEY__/$TUNNEL_KEY/" "$CHISEL_USERS"
chisel server --host 127.0.0.1 --port 8081 --authfile "$CHISEL_USERS" &

caddy run --config /app/Caddyfile --adapter caddyfile &

# If any process dies, exit so Render restarts the container.
wait -n
exit 1
