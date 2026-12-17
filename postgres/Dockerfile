# Kavel PostgreSQL image for the "Kavel PostgreSQL" Pelican egg
# (infra/pelican/eggs/egg-kavel-postgres.yaml in the panel repository). The official postgres alpine
# image plus what the egg's start script needs, run like a Pelican yolk.
ARG PG_VERSION=18.7
FROM postgres:${PG_VERSION}-alpine
ARG PG_VERSION
# tar: GNU tar (the start script uses tar --zstd for point-in-time base
# backups; busybox tar can't). iproute2: INTERNAL_IP like the yolks.
RUN apk add --no-cache tini tar zstd openssl ca-certificates iproute2 tzdata \
 && adduser -D -h /home/container container
LABEL org.opencontainers.image.title="kavel-postgres" \
      org.opencontainers.image.description="PostgreSQL ${PG_VERSION} for Kavel managed databases (Pelican egg image)" \
      org.opencontainers.image.version="${PG_VERSION}" \
      org.opencontainers.image.licenses="PostgreSQL"
COPY --chmod=755 entrypoint.sh /entrypoint.sh
USER container
ENV USER=container HOME=/home/container
WORKDIR /home/container
STOPSIGNAL SIGINT
ENTRYPOINT ["/sbin/tini", "-g", "--"]
CMD ["/entrypoint.sh"]
