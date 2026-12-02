FROM rust:1.83-bookworm AS builder

RUN apt-get update && apt-get install -y \
    pkg-config \
    libssl-dev \
    git \
    && rm -rf /var/lib/apt/lists/*

RUN git clone https://codeberg.org/Lonami/grammers.git /grammers && \
    cd /grammers && \
    git checkout 9fef0bae1e59b6138ae7777c783983934a80e129

WORKDIR /app

COPY . .

RUN cargo build --release

FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y libssl3 ca-certificates

WORKDIR /app

COPY --from=builder /app/target/release/groupbot .
COPY --from=builder /app/run.sh .

RUN chmod +x run.sh

CMD ["./run.sh"]
