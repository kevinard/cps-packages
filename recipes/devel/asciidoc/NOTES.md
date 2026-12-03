# devel/asciidoc

- Upstream: https://github.com/asciidoc/asciidoc-py3
- Releases: https://pypi.org/project/asciidoc/
- Source: PyPI's source distribution.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-modules.html#asciidoc

## Build

Built as a wheel with `--no-build-isolation` and installed into
`$DESTDIR`. The toolchain requests `library/python-setuptools`, the
project's build backend.

`a2x` needs `xmllint`, `xsltproc` and the DocBook stylesheets to make
man pages, and the package does not require them; recipes that run
`a2x`, such as `library/libjxl`, request them themselves. Whether
`devel/asciidoc` should require them is not decided.

## Tests

None: the source distribution has no test suite.
