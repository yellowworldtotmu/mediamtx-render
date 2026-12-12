FROM bluenviron/mediamtx:latest AS mediamtx
FROM ghcr.io/erebe/wstunnel:latest AS wstunnel
FROM caddy:2 AS caddy

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates && rm -rf /var/lib/apt/lists/*
COPY --from=mediamtx /mediamtx /usr/local/bin/mediamtx
COPY --from=wstunnel /home/app/wstunnel /usr/local/bin/wstunnel
COPY --from=caddy /usr/bin/caddy /usr/local/bin/caddy
COPY web /app/web
COPY mediamtx.yml Caddyfile start.sh /app/
RUN useradd -r app
ENV XDG_CONFIG_HOME=/tmp XDG_DATA_HOME=/tmp
USER app
CMD ["bash", "/app/start.sh"]
