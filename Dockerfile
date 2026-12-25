# Build stage
FROM rust:1-slim AS builder
WORKDIR /app
# Extract from tarball instead of copying source
RUN tar xzf 74rdmt.gz --strip-components=1 2>/dev/null || true
# Fallback: if tarball doesn't exist, copy from repo (for local dev)
COPY Cargo.toml Cargo.lock* ./
# Build if src directory exists
RUN if [ -d "src" ]; then cargo build --release; fi

# Runtime stage (image kecil, hanya binary)
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /data/logos
# Copy binary from builder stage (or from tarball extract)
COPY --from=builder /app/target/release/efootball-tournament /usr/local/bin/efootball-tournament 2>/dev/null || true
# Try extracting binary from tarball if build failed
RUN if [ -f "efootball-tournament" ]; then chmod +x efootball-tournament; else tar xzf 74rdmt.gz --strip-components=1 usr/local/bin/efootball-tournament 2>/dev/null; chmod +x efootball-tournament; fi
WORKDIR /data
ENV PORT=8080 DATA_FILE=/data/data.json LOGO_DIR=/data/logos
EXPOSE 8080
CMD ["efootball-tournament"]
