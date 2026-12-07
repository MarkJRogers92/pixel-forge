#!/usr/bin/env bash
# Render every dream program to dreams/out/<name>.png plus an 8x preview.
set -e
cd "$(dirname "$0")/.."
for p in dreams/programs/${1:-*}.json; do
  n=$(basename "$p" .json)
  ./forge.sh render "$p" -o "dreams/out/$n.png" --preview "dreams/out/$n@8x.png" >/dev/null
  echo "rendered $n"
done
