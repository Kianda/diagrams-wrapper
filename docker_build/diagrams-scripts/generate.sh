#!/bin/sh

# Draw a *.py file, or every *.py inside a folder. Fails if one of them fails.
#
# The code runs with the mirrored folder inside 'images' as the working
# directory, so that is where its images are written.

code=/diagrams-data/code
images=/diagrams-data/images

find "$1" -type f -iname "*.py" | sort | {
  failed=0
  while read -r py; do
    name="${py#"$code"/}"
    dir=$(dirname "$images/$name")
    mkdir -p "$dir"
    if (cd "$dir" && python3 "$py" 2>&1 < /dev/null); then
      echo "[$(date '+%H:%M:%S')] ✓ $name"
    else
      echo "[$(date '+%H:%M:%S')] ✗ $name"
      failed=1
    fi
  done
  exit "$failed"
}
