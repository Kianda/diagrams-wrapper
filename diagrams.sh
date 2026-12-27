#!/bin/bash

# work from any folder
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

NAME=diagrams-wrapper

# the container runs as you, so the images belong to you
DIAGRAMS_UID=$(id -u)
DIAGRAMS_GID=$(id -g)
export DIAGRAMS_UID DIAGRAMS_GID

usage() {
    cat <<EOF
Usage: ./diagrams.sh <command>

  start    start (or restart) and draw what is new or changed
  stop     stop
  logs     follow what is being drawn, Ctrl+C to leave
  all      clear the images folder and draw everything again
  update   download the latest image and restart
  shell    open a shell inside the container
EOF
}

is_running() {
    [ "$(docker inspect -f '{{.State.Status}}' "$NAME" 2>/dev/null)" = "running" ]
}

need_running() {
    is_running && return
    echo "Not running. Start it with: ./diagrams.sh start" >&2
    exit 1
}

start() {
    mkdir -p data/code data/images
    # the container may come from another copy of this folder
    docker inspect "$NAME" >/dev/null 2>&1 && docker rm -f "$NAME" >/dev/null
    docker compose up -d || exit 1

    # show the first drawing until the container is ready
    docker logs -f "$NAME" 2>&1 &
    local logs_pid=$! output
    while true; do
        output=$(docker logs "$NAME" 2>&1)
        case "$output" in
            *"Watching data/code"*) break ;;
            *"Watches established."*)
                kill "$logs_pid" 2>/dev/null
                docker compose down
                echo "The downloaded image is too old for this script. Run: ./diagrams.sh update" >&2
                exit 1 ;;
        esac
        if ! is_running; then
            kill "$logs_pid" 2>/dev/null
            echo "The container did not start." >&2
            exit 1
        fi
        sleep 0.2
    done
    sleep 0.2
    kill "$logs_pid" 2>/dev/null
    wait "$logs_pid" 2>/dev/null
    echo "Running in the background. See every save with: ./diagrams.sh logs"
}

case "$1" in
    start)  start ;;
    stop)   docker compose down ;;
    logs)   need_running; docker logs -f --tail 50 "$NAME" ;;
    all)    need_running; docker exec "$NAME" sh /diagrams-scripts/runall.sh ;;
    update) docker compose pull && start ;;
    shell)  need_running; docker exec -it -w /diagrams-data "$NAME" sh -l ;;
    "")     usage ;;
    *)      echo "Unknown command: $1" >&2; usage >&2; exit 1 ;;
esac
