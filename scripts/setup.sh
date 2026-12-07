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
# A venv made by uv (or with --without-pip) has no pip: use uv if it is
# installed, otherwise bootstrap pip into the venv.
if .venv/bin/python -m pip --version >/dev/null 2>&1; then
  .venv/bin/python -m pip install -q --upgrade pip
  .venv/bin/python -m pip install -q -r requirements.lock
elif command -v uv >/dev/null; then
  uv pip install -q --python .venv/bin/python -r requirements.lock
elif .venv/bin/python -m ensurepip --upgrade >/dev/null 2>&1; then
  .venv/bin/python -m pip install -q -r requirements.lock
else
  echo "The .venv has no pip, and neither uv nor ensurepip is available." >&2
  echo "Install uv, or rename .venv and rerun ./forge.sh setup to recreate it." >&2
  exit 1
fi

echo "== Editor"
[ -f editor/package.json ] || git submodule update --init editor
if command -v npm >/dev/null; then
  # npm prints hundreds of lines (install warnings, audit, every built file):
  # keep them in a log and show it only when the build fails.
  log="$(mktemp -t forge-editor-build.XXXXXX)"
  if (cd editor && PUPPETEER_SKIP_DOWNLOAD=true npm ci --no-audit --no-fund && npm run build) >"$log" 2>&1; then
    echo "editor built"
    rm -f "$log"
  else
    tail -n 30 "$log" >&2
    echo "Editor build failed; full log: $log" >&2
    exit 1
  fi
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
