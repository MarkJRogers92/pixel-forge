#!/bin/bash
# Pixel Forge launcher: ./forge.sh setup | serve | make "..." | mcp | ...
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ "$1" = "setup" ]; then
  exec "$DIR/scripts/setup.sh"
fi
if [ ! -x "$DIR/.venv/bin/python" ]; then
  echo "Pixel Forge is not set up yet: run ./forge.sh setup" >&2
  exit 1
fi
cd "$DIR" && exec "$DIR/.venv/bin/python" -m forge "$@"
