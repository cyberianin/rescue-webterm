#!/usr/bin/env bash
set -euo pipefail

TTYD_USER="${TTYD_USER:-admin}"
TTYD_PORT="${TTYD_PORT:-7681}"
TTYD_MAX_CLIENTS="${TTYD_MAX_CLIENTS:-2}"

if [ -z "${TTYD_PASSWORD:-}" ]; then
    echo "ERROR: TTYD_PASSWORD is empty"
    echo "Set TTYD_PASSWORD in .env"
    exit 1
fi

echo "Starting rescue web terminal"
echo "Port: ${TTYD_PORT}"
echo "User: ${TTYD_USER}"
echo "Max clients: ${TTYD_MAX_CLIENTS}"

exec /usr/local/bin/ttyd \
    -W \
    -p "${TTYD_PORT}" \
    -i 0.0.0.0 \
    -c "${TTYD_USER}:${TTYD_PASSWORD}" \
    -m "${TTYD_MAX_CLIENTS}" \
    -T xterm-256color \
    -- \
    nsenter \
        -t 1 \
        -m \
        -u \
        -i \
        -n \
        -p \
        -- \
        /bin/bash -l