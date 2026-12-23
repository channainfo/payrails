# payrails

A typed, zero-dependency payment gateway library with retries, plugins, webhooks
and a full test suite.

Built as a `uv` library project, so every setup step is reproducible from committed
code (Infrastructure-as-Code) — no hidden manual steps.

- **Python:** 3.13 · **Package manager:** [uv](https://docs.astral.sh/uv/) 0.13.7 · **Layout:** `src/payrails/`

## Setup

From the project root, build the environment (a `.venv` pinned to the lockfile):

```sh
make setup
```

This is idempotent — re-running just re-syncs the environment. It wraps
[`scripts/bootstrap.sh`](scripts/bootstrap.sh), which also recreates the scaffold
from scratch if it is missing.

## Make targets

- `make setup` — bootstrap from scratch (scaffold guard + `uv sync`)
- `make sync` — build/update `.venv` to match `uv.lock`
- `make lock` — re-resolve deps from `pyproject.toml` and rewrite `uv.lock`
- `make clean` — remove `.venv` (keeps source and lockfile)

## Dependencies — keep them synced with the IaC

Add and remove packages **only** through `uv`, never `pip`:

```sh
uv add <pkg>        # updates pyproject.toml + uv.lock + installs into .venv
uv remove <pkg>
```

`uv add` keeps `pyproject.toml` and `uv.lock` in sync in one step. `pip install`
and `uv pip install` only mutate `.venv` and drift from the lockfile, breaking
reproducibility — so they are disallowed.

> This is enforced for Claude Code via `.claude/settings.json` hooks: `pip install`
> is blocked (steering to `uv add`), and after `uv add`/`uv remove` you're reminded
> to commit the changes. The hooks load when Claude Code runs with this project as a
> working directory.

**Always commit `pyproject.toml` and `uv.lock` together** after a dependency change —
the lockfile is the reproducibility anchor:

```sh
git add pyproject.toml uv.lock
```

## How this project was created (genesis)

Recorded verbatim so it can be traced and rerun — run from the folder that will
contain the project:

```sh
uv init --lib payrails --python 3.13
```

The full, idempotent recipe lives in [`scripts/bootstrap.sh`](scripts/bootstrap.sh).
