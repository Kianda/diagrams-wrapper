#!/bin/bash

# work from any folder
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

NAME=diagrams-wrapper

# the container runs as you, so the images belong to you
DIAGRAMS_UID=$(id -u)
DIAGRAMS_GID=$(id -g)
export DIAGRAMS_UID DIAGRAMS_GID

start() {
    mkdir -p data/code data/images
    # the container may come from another copy of this folder
    docker inspect "$NAME" >/dev/null 2>&1 && docker rm -f "$NAME" >/dev/null
    docker compose up -d && echo "Started. See what is being drawn with: ./diagrams.sh logs"
}

case "$1" in
    start)  start ;;
    stop)   docker compose down ;;
    logs)   docker logs -f --tail 50 "$NAME" ;;
    all)    docker exec "$NAME" sh /diagrams-scripts/runall.sh ;;
    update) docker compose pull && start ;;
    shell)  docker exec -it -w /diagrams-data "$NAME" sh -l ;;
    *)
        cat <<EOF
Usage: ./diagrams.sh <command>

  start    start (or restart) and draw everything
  stop     stop
  logs     follow what is being drawn, Ctrl+C to leave
  all      clean and regenerate all the images
  update   download the latest image and restart
  shell    open a shell inside the container
EOF
        exit 1 ;;
esac
