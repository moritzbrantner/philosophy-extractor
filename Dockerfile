FROM rust:1.100-bookworm@sha256:ee8a3230f0354f37138a93947f3e75893448215e160623e125340aa2da114b1d AS builder

WORKDIR /app

COPY Cargo.toml Cargo.lock ./
COPY apps ./apps
COPY packages ./packages

RUN cargo build --release -p philosophy-extractor-api

FROM debian:bookworm-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c

RUN groupadd --system app \
    && useradd --system --gid app --uid 10001 --home-dir /nonexistent --no-create-home app

COPY --from=builder /app/target/release/philosophy-extractor-api /usr/local/bin/philosophy-extractor-api

ENV PHILOSOPHY_EXTRACTOR_API_ADDR=0.0.0.0:8080

EXPOSE 8080

USER app

CMD ["philosophy-extractor-api"]
