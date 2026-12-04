# library/python-wcag-contrast-ratio

- Upstream: https://github.com/gsnedders/wcag-contrast-ratio
- Releases: https://pypi.org/project/wcag-contrast-ratio/
- Source: GitHub's archive of the `0.9` tag. The PyPI sdist leaves out
  `LICENSE`.

Written for this tree as a test dependency of `library/python-pygments`,
whose `tests/contrast` checks its styles with it; no book page.

## Build

`setup.py` imports `distutils`, which Python 3.12 removed; setuptools
provides it when pip builds the wheel with setuptools' legacy backend.

## Tests

pytest runs `test.py`, with hypothesis for its property tests, against
the built wheel in a venv, from a copy outside the source tree.
