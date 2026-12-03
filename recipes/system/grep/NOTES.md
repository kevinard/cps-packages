# system/grep

- Upstream: https://www.gnu.org/software/grep/
- Releases: https://ftp.gnu.org/gnu/grep/
- Source: ftp.gnu.org.
- Book: none followed. The LFS inventory maps LFS 13.1-systemd section
  8.38 (Grep) to this recipe, but the recipe predates the LFS import and
  builds its own way.

## Build

Grep is part of the compiler loop (`build/base`'s runtime closure), so it
requests `build/base` with `bootstrap=#true`; see `docs/bootstrap.md`.
PCRE support is on (`--enable-perl-regexp`) and translations are off
(`--disable-nls`; the reason is not recorded). The build sets hardening
flags (`_FORTIFY_SOURCE=3`, full RELRO).

`egrep` and `fgrep` are deprecated shell wrappers, so the recipe discards
them. Build toolchains get them from `build/minimal` for old test
scripts.

## Tests

`make check` runs the upstream suite.
