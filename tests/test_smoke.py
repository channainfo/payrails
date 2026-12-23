"""Smoke tests — standard library only (unittest), no third-party deps.

Proves the package is importable, runnable, and ships its typing marker, so the
project is verifiably correct before committing. A richer suite (pytest) comes later.
"""

import importlib.util
import unittest
from pathlib import Path


class TestSmoke(unittest.TestCase):
    def test_package_is_importable(self) -> None:
        import payrails  # noqa: F401 — import is the assertion

    def test_hello_returns_expected_string(self) -> None:
        import payrails

        self.assertEqual(payrails.hello(), "Hello from payrails!")

    def test_ships_py_typed_marker(self) -> None:
        spec = importlib.util.find_spec("payrails")
        assert spec is not None and spec.origin is not None
        marker = Path(spec.origin).parent / "py.typed"
        self.assertTrue(marker.exists(), "payrails should ship a py.typed marker")


# Python sets __name__ based on how this file is loaded:
#   - run directly  (`python tests/test_smoke.py`)      -> __name__ == "__main__"
#   - imported       (`make test` -> unittest discover) -> __name__ == "test_smoke"
# So this block runs the suite only when the file is launched directly. Under
# `make test` the file is imported (__name__ == "test_smoke"), the block is
# skipped, and the discovery runner collects and runs the tests itself.
if __name__ == "__main__":
    unittest.main()
