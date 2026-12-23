"""payrails — a typed, zero-dependency payment gateway library.

Retries, plugins, webhooks and a full test suite. This module currently exposes
a single placeholder entry point while the gateway core is built out.
"""


def hello() -> str:
    """Return the package's greeting.

    A minimal, importable entry point used by the smoke tests to prove the
    package installs and imports correctly.
    """
    return "Hello from payrails!"
