# Build stage
FROM rust:1-slim AS builder
WORKDIR /app
# Copy Cargo files first (cached dependency install)
COPY Cargo.toml Cargo.lock* ./
# Build aplikasi Rust
RUN cargo build --release

# Runtime stage (image kecil, hanya binary)
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /data/logos
# Copy binary hasil build dari stage builder
COPY --from=builder /app/target/release/efootball-tournament /usr/local/bin/efootball-tournament
WORKDIR /data
ENV PORT=8080 DATA_FILE=/data/data.json LOGO_DIR=/data/logos
EXPOSE 8080
CMD ["efootball-tournament"]
