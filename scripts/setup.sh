#!/usr/bin/env bash
# One-step setup for a fresh clone: Python venv, pinned dependencies, the Piskel
# editor build and the bundled DEAD MALL project. Safe to run again.
set -euo pipefail
cd "$(dirname "$0")/.."

PY="${PYTHON:-}"
if [ -z "$PY" ]; then
  for candidate in python3.11 python3.12 python3.13 python3; do
    if command -v "$candidate" >/dev/null; then PY="$candidate"; break; fi
  done
fi
[ -n "$PY" ] || { echo "Python 3.11+ not found (set PYTHON=/path/to/python)" >&2; exit 1; }

echo "== Python environment ($PY)"
[ -x .venv/bin/python ] || "$PY" -m venv .venv
.venv/bin/python -m pip install -q --upgrade pip
.venv/bin/python -m pip install -q -r requirements.lock

echo "== Editor"
[ -f editor/package.json ] || git submodule update --init editor
if command -v npm >/dev/null; then
  (cd editor && PUPPETEER_SKIP_DOWNLOAD=true npm ci && npm run build)
else
  echo "npm not found: skipping the editor build (needs Node.js 22.12+ for ./forge.sh serve)"
fi

echo "== Projects"
if [ -f projects.json ] && grep -q '"dead-mall"' projects.json; then
  echo "dead-mall already registered"
else
  ./forge.sh project add ./profiles/refs/dead-mall --id dead-mall --name "DEAD MALL"
fi

echo "== Done. Run the tests with: .venv/bin/python -m pytest -q tests"
