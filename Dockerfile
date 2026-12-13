FROM bluenviron/mediamtx:latest AS mediamtx
FROM caddy:2 AS caddy

# Chisel is a TCP tunnel over WebSocket. The version is pinned so a sudden
# upstream change cannot break publishing.
FROM debian:trixie-slim AS chisel
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl \
 && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL \
      https://github.com/jpillora/chisel/releases/download/v1.12.0/chisel_1.12.0_linux_amd64.gz \
      -o /tmp/chisel.gz \
 && echo "f3f180f1d93aa72cce4e6386f98cc06569a0146fbd65eb4423cf83e6434bcfe6  /tmp/chisel.gz" \
      | sha256sum -c - \
 && gunzip -c /tmp/chisel.gz > /usr/local/bin/chisel \
 && chmod +x /usr/local/bin/chisel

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
COPY --from=chisel /usr/local/bin/chisel /usr/local/bin/chisel
COPY --from=caddy /usr/bin/caddy /usr/local/bin/caddy
COPY web /app/web
COPY --from=card /card.mp4 /app/web/card.mp4
COPY mediamtx.yml Caddyfile start.sh /app/
RUN useradd -r app
ENV XDG_CONFIG_HOME=/tmp XDG_DATA_HOME=/tmp
USER app
CMD ["bash", "/app/start.sh"]
