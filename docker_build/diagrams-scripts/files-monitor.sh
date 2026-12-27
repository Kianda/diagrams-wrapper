#!/bin/sh

# Draw everything, then watch /diagrams-data/code and draw what changes.

code=/diagrams-data/code

inotifywait -m -r --format '%e|%w%f' \
  -e close_write -e moved_to -e create "$code" 2>&1 |
while IFS='|' read -r event path; do
  case "$event" in
    "Watches established.")
      /bin/sh /diagrams-scripts/generate.sh "$code"
      echo "Watching data/code"
      ;;
    CLOSE_WRITE*|MOVED_TO*|CREATE,ISDIR)
      /bin/sh /diagrams-scripts/generate.sh "$path"
      ;;
  esac
done
