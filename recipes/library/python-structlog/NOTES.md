# library/python-structlog

- Upstream: https://github.com/hynek/structlog
- Releases: https://pypi.org/project/structlog/
- Source: PyPI

Written for this tree as a test dependency of `library/libei`, whose
protocol tests import it; no book page.

## Build

hatchling builds it with the hatch-vcs and hatch-fancy-pypi-readme
plugins. hatch-vcs takes the version from the sdist's `PKG-INFO`.

## Tests

pytest runs the whole suite against the built wheel in a venv, with
pytest-asyncio for the async tests and time-machine for the tests that
freeze the clock. Tests for the optional
integrations (Twisted, Rich, simplejson, greenlet, colorama,
better-exceptions) skip themselves.
