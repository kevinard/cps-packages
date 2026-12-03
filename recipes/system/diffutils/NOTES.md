# system/diffutils

- Upstream: https://www.gnu.org/software/diffutils/
- Releases: https://ftp.gnu.org/gnu/diffutils/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.62 (Diffutils), as canopa-linux built
  it.

## Build

Diffutils is part of the compiler loop (`build/base`'s runtime closure),
so it requests `build/base` with `bootstrap=#true`; see
`docs/bootstrap.md`. Translations are off (`--disable-nls`); the reason
is not recorded. The build sets hardening flags (`_FORTIFY_SOURCE=3`,
full RELRO).

## Tests

`make check` runs the upstream suite.
