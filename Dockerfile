# Spunky Bot (Urban Terror 4.x admin/stats bot, GPLv2) on PyPy 2.7.
# Spunky Bot is Python 2 only; PyPy's 2.7 image is current Debian, unlike the end-of-life python:2.7 images.
ARG SPUNKY_REF=1.13.0
FROM pypy:2.7-slim AS src
ARG SPUNKY_REF
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates && rm -rf /var/lib/apt/lists/* && \
    git clone --depth 1 --branch "${SPUNKY_REF}" https://github.com/SpunkyBot/spunkybot /src && \
    rm -rf /src/.git /src/.github /src/tests /src/debian /src/doc

FROM pypy:2.7-slim
LABEL org.opencontainers.image.title="Spunky Bot for Urban Terror" \
      org.opencontainers.image.source="https://github.com/danpowell88/spunkybot-docker" \
      org.opencontainers.image.licenses="GPL-2.0-only"
RUN useradd -r -u 10001 -m -d /data -s /usr/sbin/nologin spunky
COPY --from=src /src /opt/spunkybot
COPY entrypoint.sh /opt/entrypoint.sh
RUN chmod 755 /opt/entrypoint.sh
ENV SERVER_IP=127.0.0.1 \
    SERVER_PORT=27960 \
    RCON_PASSWORD_FILE=/run/secrets/rcon \
    LOG_FILE=/log/games.log \
    LOCK_IAMGOD=true
# /data: bot code copy, conf/, data.sqlite (stats, admins, bans) and devel.log - persisted.
# /log: the Urban Terror server's games.log (read-only). The RCON password is read from RCON_PASSWORD_FILE.
VOLUME ["/data"]
USER spunky
WORKDIR /data
ENTRYPOINT ["/opt/entrypoint.sh"]
