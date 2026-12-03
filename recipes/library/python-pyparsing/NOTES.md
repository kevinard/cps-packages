# library/python-pyparsing

- Upstream: https://github.com/pyparsing/pyparsing
- Releases: https://pypi.org/project/pyparsing/
- Source: PyPI, for pyparsing and for railroad-diagrams
  (https://pypi.org/project/railroad-diagrams/), a test-only input.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-modules.html#pyparsing

## Tests

pytest runs against the staged package. The diagram tests need
railroad-diagrams, which the script installs into a private
`/build/test-site` directory on `PYTHONPATH`; it never reaches the
package. The toolchain also requests `library/python-jinja2` and
`library/python-markupsafe`, which pyparsing's diagram module imports.

canopa-linux also built matplotlib and its dependency stack (numpy,
pillow, fonttools and others) privately for the book's optional test
supports, through VM-only inputs. The curated recipe dropped that stack.
