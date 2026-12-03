# system/bash

- Upstream: https://www.gnu.org/software/bash/
- Releases: https://ftp.gnu.org/gnu/bash/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.39 (Bash)

## Patches

- `0001-select-test-drivers.patch`: `tests/run-all` runs the drivers named
  in `CPS_BASH_TESTS` instead of every `run-*` when the variable is set.
  The default is still the full suite. Local, not submitted upstream.

## Build

Bash is part of the compiler loop (`build/base`'s runtime closure), so it
requests `build/base` with `bootstrap=#true`; see `docs/bootstrap.md`.
`--without-bash-malloc --with-installed-readline` follow the book. The
manifest ships `/usr/bin/sh` as a mediated link (group `sh`, priority 50),
so another shell such as BusyBox's can provide it instead.

## Tests

CPS workers have bounded rlimits, no controlling terminal, no account
database and few locales. Unless the `FULL_TESTS` option is `1`, the
script sets `CPS_BASH_TESTS` to the 76 upstream drivers that work there;
the full mode runs every driver and needs a suitably configured worker.
Any diff output, `FAIL:` or `ERROR:` in the test log fails the build,
since upstream's harness reports anomalies only as output.

A short extra check runs the new `bash` noninteractively: Unicode string
length, an associative array, and a coprocess round trip.
`docs/lfs-migration.md` describes these checks.
