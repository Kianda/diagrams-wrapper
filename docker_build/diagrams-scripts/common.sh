# Shared by the other scripts.

code=/diagrams-data/code
images=/diagrams-data/images

# One list per *.py, with the images it made. This is how an image is removed
# when its *.py is deleted or starts using another filename.
drawn="$images/.drawn"

# Remove the images read from stdin, unless a *.py still makes them.
remove_unclaimed() {
  while read -r image; do
    grep -rqxF -e "$image" "$drawn" && continue
    rm -f "$images/$image"
    (cd "$images" && rmdir -p --ignore-fail-on-non-empty "$(dirname "$image")" 2>/dev/null)
  done
}

# Forget every *.py that is gone, and remove its images.
prune() {
  [ -d "$drawn" ] || return 0
  find "$drawn" -type f ! -path "$drawn/.marker" | while read -r list; do
    [ -f "$code/${list#"$drawn"/}" ] && continue
    old=$(cat "$list")
    rm -f "$list"
    [ -n "$old" ] && echo "$old" | remove_unclaimed
    echo "[$(date '+%H:%M:%S')] - ${list#"$drawn"/} is gone, images removed"
  done
  find "$drawn" -mindepth 1 -type d -empty -delete
}

# Draw the *.py files inside a folder that are new or changed.
draw_outdated() {
  find "$1" -type f \( -name "*.py" -o -name "*.PY" \) | sort | while read -r py; do
    list="$drawn/${py#"$code"/}"
    [ -f "$list" ] && [ ! "$py" -nt "$list" ] && continue
    /bin/sh /diagrams-scripts/generate.sh "$py"
  done
}
