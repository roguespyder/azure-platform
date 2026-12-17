#!/usr/bin/env bash

# Manage a persistent local tunnel to the Azure-hosted application.
# This script does not start, stop or modify Azure infrastructure.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

export KUBECONFIG="$ROOT/.kube/azure-platform.kubeconfig"

NAMESPACE="cloud-ai"
SERVICE="cloud-ai"
PORT="${RS_AZURE_PORT:-8080}"
URL="http://127.0.0.1:$PORT"

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/roguespyder/azure-platform"
PID_FILE="$STATE_DIR/tunnel-$PORT.pid"
LOG_FILE="$STATE_DIR/tunnel-$PORT.log"

mkdir -p "$STATE_DIR"
chmod 700 "$STATE_DIR"

is_running() {
    [[ -f "$PID_FILE" ]] || return 1

    local pid
    pid="$(cat "$PID_FILE")"

    [[ "$pid" =~ ^[0-9]+$ ]] || return 1
    kill -0 "$pid" 2>/dev/null || return 1

    local cmd
    cmd="$(ps -p "$pid" -o args= 2>/dev/null)" || return 1

    [[ "$cmd" == *"kubectl"* &&
       "$cmd" == *"port-forward"* &&
       "$cmd" == *"service/$SERVICE"* &&
       "$cmd" == *"$PORT:80"* &&
       "$cmd" == *"$KUBECONFIG"* ]]
}

health_check() {
    curl --fail --silent --show-error \
        --connect-timeout 2 \
        --max-time 5 \
        "$URL/healthz"
}

start_tunnel() {
    if is_running; then
        printf 'Tunnel already running: %s\n' "$URL"
        return 0
    fi

    rm -f "$PID_FILE"

    [[ -f "$KUBECONFIG" ]] || {
        printf 'Missing kubeconfig: %s\n' "$KUBECONFIG" >&2
        return 1
    }

    if [[ -n "$(ss -H -ltn "sport = :$PORT")" ]]; then
        printf 'Port %s is already occupied.\n' "$PORT" >&2
        printf 'Stop the existing tunnel or use RS_AZURE_PORT=8081.\n'
        return 1
    fi

    printf 'Starting Azure application tunnel...\n'

    nohup kubectl \
        --kubeconfig "$KUBECONFIG" \
        --namespace "$NAMESPACE" \
        port-forward \
        --address 127.0.0.1 \
        "service/$SERVICE" \
        "$PORT:80" \
        >"$LOG_FILE" 2>&1 </dev/null &

    local pid=$!
    printf '%s\n' "$pid" > "$PID_FILE"

    for _ in {1..30}; do
        if health_check >/dev/null 2>&1; then
            printf 'Tunnel ready: %s\n' "$URL"
            printf 'PID: %s\n' "$pid"
            printf 'Log: %s\n' "$LOG_FILE"
            return 0
        fi

        if ! kill -0 "$pid" 2>/dev/null; then
            break
        fi

        sleep 1
    done

    printf 'Tunnel failed to become healthy.\n' >&2
    tail -n 20 "$LOG_FILE" >&2 || true
    stop_tunnel
    return 1
}

stop_tunnel() {
    if is_running; then
        local pid
        pid="$(cat "$PID_FILE")"
        kill "$pid"
        printf 'Tunnel stopped.\n'
    else
        printf 'No managed tunnel running.\n'
    fi

    rm -f "$PID_FILE"
}

status_tunnel() {
    if ! is_running; then
        printf 'Tunnel: stopped\n'
        return 1
    fi

    printf 'Tunnel: running\n'
    printf 'PID: %s\n' "$(cat "$PID_FILE")"
    printf 'URL: %s\n' "$URL"
    printf 'Log: %s\n' "$LOG_FILE"

    printf 'Application health: '
    health_check
    printf '\n'
}

case "${1:-start}" in
    start)
        start_tunnel
        ;;
    stop)
        stop_tunnel
        ;;
    restart)
        stop_tunnel
        sleep 1
        start_tunnel
        ;;
    status)
        status_tunnel
        ;;
    open)
        start_tunnel
        firefox --new-tab "$URL" >/dev/null 2>&1 &
        ;;
    logs)
        tail -n 50 "$LOG_FILE"
        ;;
    *)
        printf 'Usage: %s {start|stop|restart|status|open|logs}\n' "$0"
        exit 2
        ;;
esac
