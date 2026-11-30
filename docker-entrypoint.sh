#!/bin/bash

set -euo pipefail

install -d -o tipi -g tipi /var/log/tipi /home/tipi/tipi_disk

if [ -e /home/tipi/log ] && [ ! -L /home/tipi/log ]; then
  rm -rf /home/tipi/log
fi

if [ ! -L /home/tipi/log ]; then
  ln -s /var/log/tipi /home/tipi/log
fi

if [ ! -f /home/tipi/tipi.uuid ]; then
  python3 - <<'PY' >/home/tipi/tipi.uuid
import uuid
print(uuid.uuid1())
PY
fi

if [ ! -f /home/tipi/.emulation ]; then
  printf '# TIPI Websocket\nNFS_ENABLED=0\nPDF_ENABLED=0\n' >/home/tipi/.emulation
fi

if [ ! -f /home/tipi/tipi.config ]; then
  printf 'CUSTOM_BINS=0\nTIPI_SIG_DELAY=0\n' >/home/tipi/tipi.config
fi

if [ -z "$(ls -A /home/tipi/tipi_disk)" ]; then
  cp -R /home/tipi/tipi/setup/bin/. /home/tipi/tipi_disk/
fi

chown -R tipi:tipi /home/tipi/.emulation /home/tipi/tipi.config /home/tipi/tipi.uuid /var/log/tipi

exec su -s /bin/bash tipi -c 'exec "$0" "$@"' "$@"
