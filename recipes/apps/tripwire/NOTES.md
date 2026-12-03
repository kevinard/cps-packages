# apps/tripwire

- Upstream: https://github.com/Tripwire/tripwire-open-source
- Releases: https://github.com/Tripwire/tripwire-open-source/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/tripwire.html

## Build

The `sed` edits of `installer/install.cfg`, the `Makefile.am` files and
the man page makefiles, `autoreconf -fi`, and `CPPFLAGS=-std=c++11` are
the book's.

The upstream install hook generates host-specific signing keys and a
signed configuration, which must not enter a package. The script skips
it and installs the four programs (`tripwire`, `twadmin`, `twprint`,
`siggen`) and eight man pages by hand, checks those counts, and ships
the policy files and installer as documentation. No keys, passwords,
reports or database are packaged.

The installer gives the programs mode 0550. The manifest sets the
shipped mode, and CPS strips the programs in place, so the script
installs them writable (0755).

## Tests

`make check` runs the Perl harness in `src/test-harness` (`twtest.pl`,
which creates keys, a policy and a database in a scratch tree and runs
the four programs against it) and the unit tests in `bin/twtest all`.
The toolchain requests `devel/perl` for the harness and
`system/procps-ng` for the `ps` the siggen test hashes.

All 23 harness tests pass. `twtest` passes 103 unit tests and skips 6
by itself: five are disabled or unimplemented upstream
(`CodeConvert/DbToMb`, `CodeConvert/MbToDb`, `FCODatabaseFile/Basic`,
`TextReportViewer/Basic`, `UserNotifyStdout/Basic`), and
`TWLocale/Itoa` needs a locale with `,` grouping, which the build root
does not have.

## License

The source headers say GPL version 2 or later. `src/cryptlib` is under
Wei Dai's 1998 Crypto++ compilation license, which has no SPDX
identifier, so it stays `LicenseRef-CryptoPP-1998`; the script installs
`src/cryptlib/license.txt`.
