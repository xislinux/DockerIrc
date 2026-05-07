FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies and IRC software
RUN apt-get update && apt-get install -y \
    build-essential \
    pkg-config \
    libssl-dev \
    zlib1g-dev \
    libargon2-dev \
    libpq-dev \
    sqlite3 \
    libsqlite3-dev \
    wget \
    gnupg \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Install InspIRCd
RUN wget -O /tmp/inspircd.tar.gz https://github.com/inspircd/inspircd/archive/refs/tags/v4.0.1.tar.gz \
    && cd /tmp \
    && tar xzf inspircd.tar.gz \
    && cd inspircd-4.0.1 \
    && ./configure --prefix=/usr --enable-extras="m_ssl_openssl.cpp m_sqlite3.cpp m_ldapauth.cpp" \
    && make -j$(nproc) \
    && make install \
    && rm -rf /tmp/inspircd*

# Install Anope IRC Services
RUN wget -O /tmp/anope.tar.gz https://github.com/anope/anope/archive/refs/tags/2.0.14.tar.gz \
    && cd /tmp \
    && tar xzf anope.tar.gz \
    && cd anope-2.0.14 \
    && ./Config -quick \
    && cd build \
    && make -j$(nproc) \
    && make install \
    && rm -rf /tmp/anope*

# Create directories
RUN mkdir -p /ircd/conf /ircd/logs /ircd/data \
    && mkdir -p /anope/conf /anope/data /anope/logs \
    && useradd -r -s /bin/false ircd \
    && chown -R ircd:ircd /ircd /anope

# Copy configuration files
COPY inspircd.conf /ircd/conf/inspircd.conf
COPY inspircd.motd /ircd/conf/inspircd.motd
COPY services.conf /anope/conf/services.conf
COPY entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh \
    && chown ircd:ircd /entrypoint.sh

# Expose ports
# 6667: plain IRC
# 6697: SSL IRC
# 7000: Anope control
EXPOSE 6667 6697 7000

USER ircd
WORKDIR /ircd

ENTRYPOINT ["/entrypoint.sh"]
