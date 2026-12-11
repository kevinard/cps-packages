# library/python-lxml

- Upstream: https://lxml.de/ (repository: https://github.com/lxml/lxml)
- Releases: https://pypi.org/project/lxml/
- Source: the PyPI sdist. It ships the Cython-generated C files, so the
  build needs no Cython (the tree's 3.3.1 is older than the 3.3.2 lxml
  would regenerate them with).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/python-lxml

## Build

setuptools against the system libxml2 and libxslt. Arch's
`python-lxml-docs` (Sphinx HTML) is not packaged. The licenses are
`LICENSE.txt`, `LICENSES.txt` and `doc/licenses/`; Arch also extracts the
ISO Schematron notices from the XSL files, which `LICENSES.txt` already
names.

## Tests

`test.py` runs upstream's suite against an in-place build
(`setup.py build_ext -i`), which reuses the objects of the wheel build.
The html5lib, BeautifulSoup and cssselect tests skip themselves; those
modules are not in the tree.
