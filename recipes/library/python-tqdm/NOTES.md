# library/python-tqdm

- Upstream: https://github.com/tqdm/tqdm
- Releases: https://pypi.org/project/tqdm/
- Source: the PyPI sdist, which carries the tests.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/python-tqdm

## Build

setuptools with setuptools-scm. The bash completion is installed as Arch
does.

## Tests

`pytest` with pytest-timeout and pytest-asyncio (Arch runs none). The
numpy, pandas, dask, keras, rich and tkinter tests skip themselves; none
of those modules is in the tree.
The lock benchmark needs more than the default 30 seconds when other
recipes are building. The per-test limit is 120 seconds.
