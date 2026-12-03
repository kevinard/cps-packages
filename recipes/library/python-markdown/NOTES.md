# library/python-markdown

- Upstream: https://python-markdown.github.io/ (https://github.com/Python-Markdown/markdown)
- Releases: https://pypi.org/project/Markdown/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#markdown

## Build

The toolchain requests `library/python-setuptools`, the build backend,
which the imported recipe lacked.

## Tests

`python -m unittest discover tests`, upstream's own runner (`tox.ini`),
runs against the built wheel in a venv, with the tree's
`library/python-yaml`; canopa-linux copied PyYAML's module out of its
source archive instead. canopa-linux ran pytest and ignored
`tests/test_syntax/extensions/test_md_in_html.py`: that module imports
unittest's `TestSuite`, and pytest 9 reports the class it cannot collect
as a collection error (`-W ignore::pytest.PytestCollectionWarning` does
not help). With unittest the whole suite runs, and the toolchain no longer
needs pytest. canopa-linux's pytest recording plugin and review script are
gone.
