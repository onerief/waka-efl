# Build stage
FROM rust:1-bookworm AS builder
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends pkg-config build-essential \
    && rm -rf /var/lib/apt/lists/*
# Copy project files. On GitHub, source folders are bundled in waka-efl-src.tar.gz.
COPY . .
RUN if [ ! -f src/main.rs ] && [ -f waka-efl-src.tar.gz ]; then tar xzf waka-efl-src.tar.gz; fi
RUN cargo build --release

# Runtime stage (image kecil, hanya binary)
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /data/logos
# Copy binary hasil build dari stage builder
COPY --from=builder /app/target/release/efootball-tournament /usr/local/bin/efootball-tournament
# Logo bawaan (tim yang logonya tersimpan di database)
COPY --from=builder /app/logos/ /data/logos/
WORKDIR /data
ENV PORT=80 DATA_FILE=/data/data.json LOGO_DIR=/data/logos
EXPOSE 80
CMD ["efootball-tournament"]
