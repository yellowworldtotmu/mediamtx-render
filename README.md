# MediaMTX on Render (free plan)

[MediaMTX](https://github.com/bluenviron/mediamtx) behind one HTTPS port.

Render only accepts web traffic, so RTMP/RTSP publishing goes through a
[wstunnel](https://github.com/erebe/wstunnel) WebSocket tunnel. WebRTC and SRT
are off (they need ports Render does not offer).

## Environment variables
- `PUBLISH_PASS`: password for publishing (user `publisher`)
- `TUNNEL_KEY`: secret path for the tunnel

## Admin menu
`/admin/`, sign in with `PUBLISH_PASS`. Streams added there are lost on restart; use Restore or Import to bring them back.

## Publish from OBS
1. Download the wstunnel client on the PC that runs OBS.
2. Keep this command running in a terminal:

       wstunnel client -P TUNNEL_KEY -L tcp://1935:127.0.0.1:1935 wss://YOUR-SERVICE.onrender.com

3. In OBS: Settings > Stream > Service `Custom`
   - Server: `rtmp://127.0.0.1:1935`
   - Stream key: `live?user=publisher&pass=PUBLISH_PASS`

### Known problem (12 Dec 2026)
The tunnel opens through the Render edge, but the connection drops on the first
RTMP byte. Publishing from OBS therefore fails on this host. The same tunnel
works against a local origin, so the cause is the host proxy, not the client or
OBS. Watch and admin pages are not affected.

## Watch
`https://YOUR-SERVICE.onrender.com/live/` (player) or `/live/index.m3u8` (HLS URL).

## Pull from a camera instead
Add env var `MTX_PATHS_CAM_SOURCE=rtsp://user:pass@public-camera-address:554/...`
then watch `/cam/`.

## Free plan limits
Sleeps after 15 minutes without incoming requests, 750 instance hours and
limited bandwidth per month across the workspace.
