FROM debian:bookworm

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    git \
    libcurl4-openssl-dev \
    libsqlite3-dev \
    libssl-dev \
    php \
    python3 \
    python3-dev \
    python3-pip \
    python3-setuptools \
    python3-yaml \
    sqlite3 \
    sudo \
    virtualenv \
 && rm -rf /var/lib/apt/lists/*

ARG HOST_UID=1000
ARG HOST_GID=1000

RUN groupadd --system --gid ${HOST_GID} tipi && useradd --system --create-home --uid ${HOST_UID} --gid ${HOST_GID} --shell /bin/bash tipi

WORKDIR /home/tipi/tipi

COPY --chown=tipi:tipi . /home/tipi/tipi

RUN git clone https://github.com/endlos99/xdt99.git /home/tipi/xdt99 \
 && git clone https://github.com/dnotq/tidbit.git /home/tipi/tidbit \
 && chown -R tipi:tipi /home/tipi/xdt99 /home/tipi/tidbit

RUN su -s /bin/bash tipi -c 'cd /home/tipi/tipi/services && ./setup.sh' \
 && su -s /bin/bash tipi -c 'cd /home/tipi/tipi/htdocs && ./setup.sh'

RUN install -d -o tipi -g tipi /home/tipi/tipi_disk /var/log/tipi \
 && printf '# TIPI Websocket\nNFS_ENABLED=0\nPDF_ENABLED=0\n' > /home/tipi/.emulation \
 && printf 'CUSTOM_BINS=0\nTIPI_SIG_DELAY=0\n' > /home/tipi/tipi.config \
 && cp -R /home/tipi/tipi/setup/bin/. /home/tipi/tipi_disk/ \
 && chown tipi:tipi /home/tipi/.emulation /home/tipi/tipi.config

COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
COPY docker/tipi.service /etc/systemd/system/tipi.service

RUN chmod 755 /usr/local/bin/docker-entrypoint.sh

VOLUME ["/home/tipi/tipi_disk"]

EXPOSE 9901

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["/home/tipi/tipi/services/tipi.sh"]
