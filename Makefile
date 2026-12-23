# payrails — reproducible entry points.
# Everything the project needs is a `make` target; no hidden manual steps.

.DEFAULT_GOAL := help

.PHONY: help setup lock sync test verify clean

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN{FS=":.*?## "}{printf "  \033[1m%-10s\033[0m %s\n", $$1, $$2}'

setup: ## Bootstrap from scratch (idempotent): scaffold guard + uv sync
	./scripts/bootstrap.sh

sync: ## Build/update .venv to match uv.lock
	uv sync

lock: ## Re-resolve deps from pyproject.toml and rewrite uv.lock
	uv lock

test: ## Run the smoke suite (standard-library unittest, no third-party deps)
# `uv run` executes inside the project venv (where payrails is installed), so imports resolve.
# `unittest discover` auto-finds tests — no list to maintain: -s tests searches the tests/ dir,
# -p "test_*.py" collects only files matching that pattern, -v prints one line per test.
	uv run python -m unittest discover -s tests -p "test_*.py" -v

verify: ## Commit gate: lockfile in sync, env reproducible, package imports, builds, tests pass
	uv lock --check
	uv sync --frozen
	uv run python -c "import payrails; print(payrails.hello())"
	uv build
	$(MAKE) test
	@echo ">> verify OK — safe to commit"

clean: ## Remove the venv (keeps your source and lockfile)
	rm -rf .venv
