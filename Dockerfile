FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TTYD_VERSION=1.7.7

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    ca-certificates \
    curl \
    util-linux \
    procps \
    iproute2 \
    iptables \
    iputils-ping \
    dnsutils \
    net-tools \
    nano \
    vim-tiny \
    htop \
    less \
    jq \
    grep \
    sed \
    gawk \
    findutils \
    tar \
    gzip \
    xz-utils \
    unzip \
    rsync \
    openssh-client \
    && rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    arch="$(dpkg --print-architecture)"; \
    case "$arch" in \
        amd64) ttyd_asset="ttyd.x86_64" ;; \
        arm64) ttyd_asset="ttyd.aarch64" ;; \
        *) echo "Unsupported architecture: $arch"; exit 1 ;; \
    esac; \
    curl -fsSL \
        "https://github.com/tsl0922/ttyd/releases/download/${TTYD_VERSION}/${ttyd_asset}" \
        -o /usr/local/bin/ttyd; \
    chmod +x /usr/local/bin/ttyd; \
    /usr/local/bin/ttyd --version

WORKDIR /app

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 7681

ENTRYPOINT ["/entrypoint.sh"]