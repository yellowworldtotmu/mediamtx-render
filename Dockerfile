FROM bluenviron/mediamtx:latest AS mediamtx
FROM ghcr.io/erebe/wstunnel:latest AS wstunnel
FROM caddy:2 AS caddy

# Test card for off-air streams. Generated locally so the build needs no network
# beyond the package repositories.
FROM debian:trixie-slim AS card
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg \
 && rm -rf /var/lib/apt/lists/*
RUN ffmpeg -nostdin -loglevel error -y \
      -f lavfi -i "smptebars=size=1280x720:rate=30" \
      -f lavfi -i "sine=frequency=1000:sample_rate=48000" \
      -t 10 -c:v libx264 -preset veryfast -pix_fmt yuv420p -r 30 -g 60 -bf 0 \
      -c:a aac -ar 48000 -ac 2 -movflags +faststart /card.mp4 \
 && ffprobe -v error -show_entries stream=codec_name,width,height -of compact /card.mp4

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates \
 && rm -rf /var/lib/apt/lists/*
COPY --from=mediamtx /mediamtx /usr/local/bin/mediamtx
COPY --from=wstunnel /home/app/wstunnel /usr/local/bin/wstunnel
COPY --from=caddy /usr/bin/caddy /usr/local/bin/caddy
COPY web /app/web
COPY --from=card /card.mp4 /app/web/card.mp4
COPY mediamtx.yml Caddyfile start.sh selftest.sh /app/
RUN useradd -r app
ENV XDG_CONFIG_HOME=/tmp XDG_DATA_HOME=/tmp
USER app
CMD ["bash", "/app/start.sh"]
