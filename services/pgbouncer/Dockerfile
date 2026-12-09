FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        git \
        ca-certificates \
        autoconf \
        automake \
        libtool \
        pkg-config \
        pandoc \
        python3 \
        libevent-dev \
        libssl-dev \
        libldap2-dev \
        openssl \
        postgresql-client \
        sudo \
        vim \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash pgbouncer \
    && echo 'pgbouncer ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/pgbouncer \
    && chmod 0440 /etc/sudoers.d/pgbouncer

USER pgbouncer
WORKDIR /home/pgbouncer

CMD ["sleep", "infinity"]
