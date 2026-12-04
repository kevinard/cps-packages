# library/python-pretend

- Upstream: https://github.com/alex/pretend
- Releases: https://github.com/alex/pretend/tags
- Source: GitHub's archive of the `v1.0.9` tag. The PyPI sdist leaves out
  `test_pretend.py`.

Written for this tree as a test dependency of `library/python-packaging`;
no book page.

## Tests

pytest runs `test_pretend.py` against the built wheel in a venv, from a
copy outside the source tree so that it imports the installed module.
