# devel/perl

- Upstream: https://www.perl.org/
- Releases: https://www.cpan.org/src/5.0/
- Source: CPAN's Perl source directory.
- Book: LFS 13.1-systemd, section 8.46 (`docs/lfs-packages.tsv`)

## Patches

Both are local to this tree and not submitted upstream.

- `0001-env-null-tests.patch`: `t/op/magic.t` compares the environment
  with GNU `env`'s output, which coreutils 9.12 may quote. The patch reads
  NUL-delimited records so the test compares the original bytes, high-bit
  keys and values included. Only the test changes.
- `0002-reproducible-timestamps.patch`: `Configure` overwrote an explicit
  `cf_time` with the current clock; the patch keeps the override. It also
  makes the `patchlevel.h` time embedded in `perlbug` honor
  `SOURCE_DATE_EPOCH`.

## Build

Perl is part of the compiler loop (`docs/bootstrap.md`), so it requests
`build/base` with `bootstrap=#true`.

The `Configure` line is LFS's (system zlib and bzip2, versioned
`core_perl`, `site_perl` and `vendor_perl` directories, shared
`libperl`, threads) plus fixed `cf_by`, `myhostname`, `mydomain` and a
`cf_time` taken from `SOURCE_DATE_EPOCH`, so `Config.pm` does not record
the build host or time. The script checks that `config.sh` kept that
`cf_time`.

Core module manual pages keep Perl's default `.3` suffix. Every
`perl-*` module recipe installs its pages as `.3pm`, so a dual-life module
that ships a newer version of a core module never owns the same page as
Perl.

## Tests

`make minitest_notty` runs Perl's minimal harness, not the full
`make test` (`docs/lfs-migration.md`).

## Workarounds

Perl installs `libperl.so` and its XS modules read-only. CPS strips
debug data in place, so the script makes them owner-writable after the
install; the manifest sets the shipped modes.
