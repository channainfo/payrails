# payrails — reproducible entry points.
# Everything the project needs is a `make` target; no hidden manual steps.

# Don't leak a venv activated in the caller's shell into our recipes. If another
# project's venv is active (VIRTUAL_ENV set), uv warns and ignores it; unexporting
# it here keeps every `uv` call pinned to THIS project's .venv, warning-free.
unexport VIRTUAL_ENV

.DEFAULT_GOAL := help

.PHONY: help setup lock sync lint format typecheck test verify clean

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN{FS=":.*?## "}{printf "  \033[1m%-10s\033[0m %s\n", $$1, $$2}'

setup: ## Bootstrap from scratch (idempotent): scaffold guard + uv sync
	./scripts/bootstrap.sh

sync: ## Build/update .venv to match uv.lock
	uv sync

lock: ## Re-resolve deps from pyproject.toml and rewrite uv.lock
	uv lock

lint: ## Lint + check formatting with ruff (read-only; fails if either complains)
# `ruff check` is the linter (unused imports, bugs); `ruff format --check` fails if any file
# is not already formatted. Neither modifies files — use `make format` to apply fixes.
	uv run ruff check .
	uv run ruff format --check .

format: ## Auto-fix lint issues and reformat with ruff (modifies files)
	uv run ruff check --fix .
	uv run ruff format .

typecheck: ## Static type-check the typed package + tests with mypy
	uv run mypy src tests

test: ## Run the full suite with coverage (pytest; collects both pytest + unittest styles)
# `uv run` executes inside the project venv (where payrails is installed), so imports resolve.
# pytest auto-discovers tests/ (testpaths in pyproject [tool.pytest.ini_options]) and also
# collects the stdlib unittest TestCase in test_smoke.py. --cov reports package line coverage.
	uv run pytest --cov=payrails

verify: ## Commit gate: lock synced, env reproducible, lint + types clean, imports, builds, tests pass
	uv lock --check
	uv sync --frozen
	$(MAKE) lint
	$(MAKE) typecheck
	uv run python -c "import payrails; print(payrails.hello())"
	uv build
	$(MAKE) test
	@echo ">> verify OK — safe to commit"

clean: ## Remove the venv (keeps your source and lockfile)
	rm -rf .venv
