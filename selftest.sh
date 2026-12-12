#!/usr/bin/env bash
# Temporary diagnostic: open the publish tunnel from inside the container and
# speak RTSP through it. Prints SELFTEST OK or SELFTEST FAIL to the app log.
sleep 8
HOST="${RENDER_EXTERNAL_HOSTNAME:?}"
wstunnel client -P "$TUNNEL_KEY" -L tcp://18554:127.0.0.1:8554 "wss://$HOST" >/tmp/selftest-wstunnel.log 2>&1 &
CLIENT=$!
sleep 5
if ! exec 3<>/dev/tcp/127.0.0.1/18554; then
  echo "SELFTEST CONNECT FAIL"
  exit 0
fi
printf 'OPTIONS rtsp://127.0.0.1:8554/live RTSP/1.0\r\nCSeq: 1\r\n\r\n' >&3
REPLY=$(timeout 8 head -c 200 <&3 || true)
exec 3<&-
kill "$CLIENT" 2>/dev/null
if printf '%s' "$REPLY" | grep -q 'RTSP/1.0 200'; then
  echo "SELFTEST OK: $(printf '%s' "$REPLY" | head -1)"
else
  echo "SELFTEST FAIL: reply=[$(printf '%s' "$REPLY" | tr -d '\r\n')]"
  tail -5 /tmp/selftest-wstunnel.log
fi
