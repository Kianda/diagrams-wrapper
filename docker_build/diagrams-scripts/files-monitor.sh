#!/bin/sh

# Watch /diagrams-data/code and keep the images in line with the *.py files.

. /diagrams-scripts/common.sh

inotifywait -m -r --format '%e|%w%f' \
  -e close_write -e moved_to -e create -e delete -e moved_from "$code" 2>&1 |
while IFS='|' read -r event path; do
  case "$event" in
    "Watches established.")
      # catch up with what changed while the container was stopped
      prune
      draw_outdated "$code"
      echo "Watching data/code"
      ;;
    CREATE,ISDIR|MOVED_TO,ISDIR)
      # files can land in a new folder before it is watched
      sleep 0.2
      draw_outdated "$path"
      ;;
    CLOSE_WRITE*|MOVED_TO)
      /bin/sh /diagrams-scripts/generate.sh "$path"
      ;;
    DELETE*|MOVED_FROM*)
      prune
      ;;
  esac
done
