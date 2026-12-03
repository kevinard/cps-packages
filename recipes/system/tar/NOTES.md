# system/tar

- Upstream: https://www.gnu.org/software/tar/
- Releases: https://ftp.gnu.org/gnu/tar/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.72 (Tar)

## Patches

- `0001-tar-1-35-acl-fix-1.patch`: the LFS patch (from Gentoo) that renames tar's internal `acl_` functions so they no longer clash with `acl.h` from acl 2.4.0, which broke the build. Upstream status: under evaluation.

## Build

Tar is part of the compiler loop (`build/base`'s runtime closure), so it requests `build/base` with `bootstrap=#true`; see `docs/bootstrap.md`. `FORCE_UNSAFE_CONFIGURE=1` is set, as the book does.

## Tests

`make check` runs.
