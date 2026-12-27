#!/bin/sh

# Generate the images of a single *.py file.
#
#   Usage: generate.sh /diagrams-data/code/<subfolders>/<file>.py
#
# The diagram code runs with /diagrams-data/images/<subfolders>/ as the working
# directory, so the path of the *.py inside 'code' is replicated inside 'images'.

. /diagrams-scripts/common.sh

py="$1"

# allow only *.py
case "$py" in
  *.py|*.PY) ;;
  *) exit 0 ;;
esac
[ -f "$py" ] || exit 0

name="${py#"$code"/}"
list="$drawn/$name"
dir=$(dirname "$images/$name")

# one drawing at a time: "all" can run while a file is being saved
exec 9>/tmp/generate.lock
flock 9

mkdir -p "$dir" "$(dirname "$list")" || exit 1

# everything newer than the marker was made by this *.py
: > "$drawn/.marker"
output=$(cd "$dir" && python3 "$py" 2>&1 < /dev/null)
status=$?
now=$(date '+%H:%M:%S')

if [ "$status" -ne 0 ]; then
  line=$(echo "$output" | grep -F "File \"$py\", line " | tail -n 1 | sed 's/.*", line \([0-9]*\).*/\1/')
  echo "[$now] ✗ $name${line:+, line $line}: $(echo "$output" | tail -n 1)"
  echo "$output" | sed 's/^/    /'
  rmdir -p --ignore-fail-on-non-empty "$dir" 2>/dev/null
  exit 1
fi

old=$(cat "$list" 2>/dev/null)
new=$(cd "$images" && find . -type f -newer .drawn/.marker ! -path './.drawn/*' | sed 's#^\./##' | sort)
echo "$new" > "$list"
[ -n "$old" ] && echo "$old" | remove_unclaimed

[ -n "$output" ] && echo "$output" | sed 's/^/    /'
if [ -n "$new" ]; then
  echo "[$now] ✓ $name → $(echo "$new" | sed 's#.*/##' | paste -s -d ' ')"
else
  echo "[$now] - $name makes no image"
  rmdir -p --ignore-fail-on-non-empty "$dir" 2>/dev/null
fi
exit 0
