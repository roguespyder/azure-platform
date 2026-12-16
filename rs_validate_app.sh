#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$(realpath "$0")")"

if [[ ! -x .venv/bin/python ]]; then
    python3 -m venv .venv
fi

.venv/bin/python -m pip install -r requirements-dev.txt

.venv/bin/python -m pytest -v

docker build -t roguespyder-cloud-ai:local .

container_id="$(docker run -d \
    -p 127.0.0.1::8080 \
    roguespyder-cloud-ai:local)"

trap 'docker rm -f "$container_id" >/dev/null 2>&1 || true' EXIT

port="$(docker port "$container_id" 8080/tcp | awk -F: 'NR==1 {print $NF}')"

printf '\n===== CONTAINER HEALTH CHECK =====\n'

for attempt in {1..30}; do
    if curl -fsS "http://127.0.0.1:$port/healthz"; then
        printf '\nPASS: Container health endpoint\n'
        curl -fsS "http://127.0.0.1:$port/api/info"
        printf '\n'
        exit 0
    fi
    sleep 1
done

docker logs "$container_id"
exit 1
