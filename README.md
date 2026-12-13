# MediaMTX on Render (free plan)

[MediaMTX](https://github.com/bluenviron/mediamtx) behind one HTTPS port.

Render only accepts web traffic, so RTMP/RTSP publishing goes through a
[Chisel](https://github.com/jpillora/chisel) WebSocket tunnel. WebRTC and SRT
are off (they need ports Render does not offer).

## Environment variables
- `PUBLISH_PASS`: password for publishing (user `publisher`)
- `TUNNEL_KEY`: password for the tunnel login (user `tunnel`)

## Admin menu
`/admin/`, sign in with `PUBLISH_PASS`. Streams added there are lost on restart; use Restore or Import to bring them back.

## Publish from OBS
1. Download the Chisel client from
   <https://github.com/jpillora/chisel/releases>. Use `chisel_1.12.0_windows_amd64.zip`
   on Windows, or the matching Linux/macOS file.
2. Keep this command running in a terminal. Replace `YOUR-SERVICE` and
   `TUNNEL_KEY`:

       chisel client --auth "tunnel:TUNNEL_KEY" https://YOUR-SERVICE.onrender.com/tunnel 1935:127.0.0.1:1935

   The command opens local port 1935 and forwards it to the RTMP port in the
   Render container. It reconnects automatically.
3. In OBS: Settings > Stream > Service `Custom`
   - Server: `rtmp://127.0.0.1:1935`
   - Stream key: `live?user=publisher&pass=PUBLISH_PASS`

Use **stereo** audio in OBS. The off-air test card has stereo audio, and
MediaMTX rejects a mono publisher while that test card is in use.

The old wstunnel client cannot connect to this service.

## Status
On 13 Dec 2026, Chisel 1.12.0 carried a real RTMP publish through Render to the
`live` path. The HLS output showed the live 640x360 stream. This replaces
wstunnel, which dropped on the first RTMP data.

The OBS GUI could not run in the headless test machine. The OBS settings above
use the same RTMP path that was tested with FFmpeg.

## Watch
`https://YOUR-SERVICE.onrender.com/live/` (player) or `/live/index.m3u8` (HLS URL).

## Pull from a camera instead
Add env var `MTX_PATHS_CAM_SOURCE=rtsp://user:pass@public-camera-address:554/...`
then watch `/cam/`.

## Free plan limits
Sleeps after 15 minutes without incoming requests, 750 instance hours and
limited bandwidth per month across the workspace.
