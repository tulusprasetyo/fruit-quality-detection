# pytest configuration file
# Configures pytest behavior and fixtures

import pytest

# Register asyncio mode for pytest-asyncio
pytest_plugins = ("pytest_asyncio",)


@pytest.fixture(scope="session")
def anyio_backend():
    """Configure anyio backend for async tests."""
    return "asyncio"
