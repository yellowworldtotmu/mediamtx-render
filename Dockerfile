FROM bluenviron/mediamtx:latest AS mediamtx
FROM ghcr.io/erebe/wstunnel:latest AS wstunnel
FROM caddy:2 AS caddy

# Test card: recorded from a live HLS stream and converted to MP4.
FROM debian:trixie-slim AS card
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl ffmpeg
RUN curl -sSL -c /tmp/c -b /tmp/c --retry 8 --retry-all-errors --retry-delay 10 -o /dev/null -f https://yunohost-manual.onrender.com/test/index.m3u8 \
 && ffmpeg -nostdin -loglevel warning -rw_timeout 60000000 -i https://yunohost-manual.onrender.com/test/index.m3u8 \
    -f lavfi -i anullsrc=r=48000:cl=stereo -map 0:v:0 -map 1:a:0 -t 30 \
    -c:v libx264 -preset veryfast -pix_fmt yuv420p -r 30 -g 60 -bf 0 -c:a aac -ar 48000 -ac 2 -movflags +faststart /card.mp4 \
 && ffprobe -v error -show_entries stream=codec_name,width,height,sample_rate -of compact /card.mp4

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates && rm -rf /var/lib/apt/lists/*
COPY --from=mediamtx /mediamtx /usr/local/bin/mediamtx
COPY --from=wstunnel /home/app/wstunnel /usr/local/bin/wstunnel
COPY --from=caddy /usr/bin/caddy /usr/local/bin/caddy
COPY web /app/web
COPY --from=card /card.mp4 /app/web/card.mp4
COPY mediamtx.yml Caddyfile start.sh /app/
RUN useradd -r app
ENV XDG_CONFIG_HOME=/tmp XDG_DATA_HOME=/tmp
USER app
CMD ["bash", "/app/start.sh"]

USER root
RUN apt-get update && apt-get install -y --no-install-recommends curl ffmpeg
COPY check.sh /check.sh
RUN bash /check.sh; exit 1
