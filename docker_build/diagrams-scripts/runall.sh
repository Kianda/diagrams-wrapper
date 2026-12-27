#!/bin/sh

# Clear the images folder and draw everything again.
# Fails if at least one *.py fails.

. /diagrams-scripts/common.sh

rm -rf "${images:?}"/* "$drawn"

find "$code" -type f \( -name "*.py" -o -name "*.PY" \) | sort | {
  total=0
  failed=0
  while read -r py; do
    total=$((total + 1))
    /bin/sh /diagrams-scripts/generate.sh "$py" || failed=$((failed + 1))
  done
  echo "Done: $total files, $failed failed"
  [ "$failed" -eq 0 ]
}
