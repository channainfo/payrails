# Contributing to payrails

Thanks for your interest in contributing!

## Contributor License Agreement (required)

Every contribution must be covered by the project's
[Individual Contributor License Agreement](CLA.md). You agree to it by signing
off each commit in your pull request:

```sh
git commit -s -m "Your message"
```

That adds a `Signed-off-by: Your Name <you@example.com>` line (using your Git
`user.name`/`user.email`) certifying that you have read and agree to the CLA and
that you are entitled to license the contribution. Pull requests whose commits
are not signed off cannot be merged.

Contributing on behalf of a company? Arrange a Corporate CLA with the project
owner before submitting — see [CLA.md](CLA.md).

## Development workflow

Dependencies are managed as code (Infrastructure-as-Code). Set up and verify
with the `make` targets:

```sh
make setup       # create the .venv pinned to uv.lock
make test        # run the suite with coverage (pytest)
make lint        # ruff: lint + formatting check (read-only)
make format      # ruff: auto-fix and reformat
make typecheck   # mypy: static type checking
make verify      # the full commit gate (run this before every commit)
```

### Adding dependencies

Add and remove packages **only** through `uv` so `pyproject.toml` and `uv.lock`
stay in sync — never `pip install`:

```sh
uv add <pkg>            # runtime dependency
uv add --dev <pkg>      # dev/test dependency
uv remove <pkg>
```

Always commit `pyproject.toml` and `uv.lock` together.

## Before you commit

Run `make verify` and make sure it ends with `verify OK`. It checks that the
lockfile is in sync, the environment is reproducible, linting and types are
clean, the package imports and builds, and all tests pass. Code is considered
"done" only when `make verify` is green.

## Tests

- Write new tests as pytest functions in `tests/` (`test_*.py`); see
  [`tests/test_hello.py`](tests/test_hello.py) for the idioms we use.
- pytest also runs the standard-library `unittest` smoke suite in
  [`tests/test_smoke.py`](tests/test_smoke.py).
- Keep coverage honest — add tests alongside new behavior.
