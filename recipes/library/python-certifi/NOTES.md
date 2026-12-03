# library/python-certifi

- Upstream: https://github.com/certifi/python-certifi
- Releases: https://pypi.org/project/certifi/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#certifi

## Patches

- `0001-certifi-2026-10-19-emsign-distrust-1.patch`: removes the
  "emSign Root CA - C1" and "emSign ECC Root CA - C3" roots from
  `certifi/cacert.pem` (the manifest summary: "Mozilla CA bundle with
  affected emSign roots removed"). canopa-linux carried it; its header
  records no upstream status. After patching, the script checks the
  bundle's sha256, so the result is exactly the reviewed file.

## Build

The toolchain requests `library/python-setuptools`, certifi's build
backend.

## Tests

None run. The release ships `certifi/tests/test_certify.py`, a small
pytest suite, which is not run yet. The book gives no test command.
