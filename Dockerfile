FROM rust:latest AS builder

RUN apt-get update && apt-get install -y \
    pkg-config libssl-dev build-essential git \
    clang libclang-dev \
    python3 python3-pip python3-venv ffmpeg \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# دانلود و پچ کردن grammers
RUN git clone https://codeberg.org/Lonami/grammers /grammers && \
    cd /grammers && git checkout 9fef0bae1e59b6138ae7777c783983934a80e129

COPY . /app

RUN cd /grammers && git apply /app/patches/grammers.patch

RUN cargo build --release

# نصب پیش‌نیازهای پایتون برای سیستم ویس
RUN pip3 install --break-system-packages -r /app/requirements-voice.txt

# دستور اجرای ربات
CMD ["./target/release/groupbot"]/
