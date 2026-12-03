# library/python-chardet

- Upstream: https://github.com/chardet/chardet
- Releases: https://pypi.org/project/chardet/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#chardet

## Patches

- `0001-chardet-5-2-0-rejected-candidates-1.patch`: makes `detect_all`
  skip probers in the `NOT_ME` state, so rejected encodings are not
  reported as candidates. canopa-linux carried it; its header records
  neither the reason nor an upstream status.

## Tests

Plain pytest against the built wheel in a venv. canopa-linux's pytest
recording plugin and review script are gone.
