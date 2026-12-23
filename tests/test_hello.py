"""pytest-style tests for payrails.

Where tests/test_smoke.py uses the standard-library `unittest` framework (class
+ self.assert* methods), this file shows the pytest idioms we use going forward:

  - plain module-level functions named `test_*` (no class needed)
  - bare `assert` statements (pytest rewrites them to give rich failure output)
  - fixtures for shared setup (`@pytest.fixture`)
  - table-driven cases via `@pytest.mark.parametrize`

pytest discovers and runs BOTH styles, so the unittest smoke suite keeps working.
Run everything with `make test` (or `uv run pytest`).
"""

import pytest

import payrails


@pytest.fixture
def greeting() -> str:
    """The value under test, computed once per test that asks for it.

    A test takes the fixture by declaring a parameter with the same name;
    pytest calls the fixture and injects its return value.
    """
    return payrails.hello()


def test_hello_returns_expected_string(greeting: str) -> None:
    # Exact-match the public contract. If hello() changes, this is the test
    # that should fail first and loudest.
    assert greeting == "Hello from payrails!"


def test_hello_returns_a_str(greeting: str) -> None:
    assert isinstance(greeting, str)


def test_hello_is_pure(greeting: str) -> None:
    # Calling it again must produce the same value — no hidden state.
    assert payrails.hello() == greeting


@pytest.mark.parametrize("fragment", ["Hello", "payrails", "!"])
def test_hello_contains_fragment(greeting: str, fragment: str) -> None:
    # One logical test, three cases: pytest reports each `fragment` separately,
    # so a single failing case names exactly which fragment was missing.
    assert fragment in greeting
