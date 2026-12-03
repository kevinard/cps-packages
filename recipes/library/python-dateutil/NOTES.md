# library/python-dateutil

- Upstream: https://github.com/dateutil/dateutil
- Releases: https://pypi.org/project/python-dateutil/
- Source: PyPI

Written for this tree as a test dependency of `library/python-freezegun`
(docs/blfs-migration.md, "Test inputs"); no book page.

## Tests

pytest runs against the built wheel in a venv, with `-o filterwarnings=`
because the suite's warnings-as-errors setting predates pytest 9. Left out:

- `tests/property`: needs hypothesis, which the tree does not package.
- `tests/test_utils.py` and `tests/test_rrule.py`: need freezegun, which
  depends on this package.
- `test_tzlocal_local_time_trim_colon` (`-k`): it sets `TZ=:/etc/localtime`,
  and the sandbox has no `/etc/localtime`.

The toolchain requests `system/tzdata` (built with `zic -b fat`), so
`gettz` reads the system zoneinfo, and the local-zone and cache tests that
used to be deselected pass.
