#!/usr/bin/env bash
# payrails — reproducible bootstrap (Infrastructure-as-Code).
#
# Every setup step lives here as committed code so it can be traced and rerun;
# no hidden manual steps. Running this on a clean machine reproduces the project.
#
# GENESIS (recorded verbatim — how this project first came into being).
# Stand in the folder that will contain the project and run:
#
#     uv init --lib payrails --python 3.13
#
# That command created the payrails/ folder: pyproject.toml,
# src/payrails/{__init__.py,py.typed}, README.md, .python-version (3.13),
# .gitignore, and `git init`.
# (Tooling at genesis: uv 0.13.7, build-backend uv_build.)
#
# USAGE — the script finds its own project, so cwd doesn't matter:
#
#     make setup                    # from the project root, or
#     payrails/scripts/bootstrap.sh # from the parent folder
#
# Idempotent: it skips the genesis when payrails/ already exists and just
# re-syncs the environment to the lockfile.
set -euo pipefail

# The project name — the folder uv init creates under the parent folder.
PROJECT="payrails"

# Resolve the project root = parent of this scripts/ dir, so cwd never matters.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# 1. Genesis guard — recreate the scaffold only if it's missing. uv init makes
#    the PROJECT folder, so it runs from the parent folder.
if [[ ! -f "$ROOT/pyproject.toml" ]]; then
  echo ">> $PROJECT scaffold missing — recreating with: uv init --lib $PROJECT --python 3.13"
  cd "$ROOT/.."
  uv init --lib "$PROJECT" --python 3.13
fi

cd "$ROOT"

# 2. Reproducible environment — resolve deps and build .venv from the lockfile.
echo ">> uv sync (building .venv pinned to uv.lock)"
uv sync

echo ">> done. activate with: source .venv/bin/activate"
