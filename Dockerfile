# Build stage
FROM docker.io/library/rust:1.94.0-bookworm AS builder

ARG EXTENDDB_VERSION=1.1.0

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        git \
        cmake \
        ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src

RUN git clone \
    --depth 1 \
    --branch "v${EXTENDDB_VERSION}" \
    https://github.com/ExtendDB/extenddb.git \
    .

ENV AWS_LC_SYS_USE_SYSTEM=0

RUN EXTENDDB_GIT_HASH="$(git rev-parse HEAD)" \
    EXTENDDB_BUILD_TIME="$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    cargo build \
        --locked \
        --release \
        --package extenddb \
        --no-default-features \
        --features sqlite

RUN ldd /src/target/release/extenddb

RUN mkdir -p /runtime/var/lib/extenddb


# Runtime stage
FROM gcr.io/distroless/cc-debian13:nonroot AS runtime

ARG EXTENDDB_VERSION=1.1.0

LABEL org.opencontainers.image.title="ExtendDB SQLite" \
      org.opencontainers.image.version="${EXTENDDB_VERSION}" \
      org.opencontainers.image.source="https://github.com/ExtendDB/extenddb" \
      org.opencontainers.image.licenses="Apache-2.0"

COPY --from=builder \
    /src/target/release/extenddb \
    /usr/local/bin/extenddb

COPY --from=builder \
    /src/LICENSE \
    /src/NOTICE \
    /src/SOFTWARE-LICENSE-NOTICES.html \
    /usr/share/doc/extenddb/

COPY --from=builder --chown=65532:65532 \
    /runtime/var/lib/extenddb/ \
    /var/lib/extenddb/

ENV HOME=/var/lib/extenddb

WORKDIR /var/lib/extenddb

USER 65532:65532

RUN ["/usr/local/bin/extenddb", "--version"]

EXPOSE 18443

STOPSIGNAL SIGTERM

HEALTHCHECK --interval=10s --timeout=5s --start-period=30s --retries=5 \
    CMD ["/usr/local/bin/extenddb", "healthcheck", "--config", "/var/lib/extenddb/extenddb.toml"]

ENTRYPOINT ["/usr/local/bin/extenddb"]

CMD ["serve", "--config", "/var/lib/extenddb/extenddb.toml", "--foreground"]
