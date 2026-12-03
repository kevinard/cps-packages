# system/sed

- Upstream: https://www.gnu.org/software/sed/
- Releases: https://ftp.gnu.org/gnu/sed/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.34 (Sed), as canopa-linux built it.

## Build

Sed is part of the compiler loop (`build/base`'s runtime closure), so it
requests `build/base` with `bootstrap=#true`; see `docs/bootstrap.md`.
Translations are off (`--disable-nls`); the reason is not recorded. The
build sets hardening flags (`_FORTIFY_SOURCE=3`, full RELRO).

## Tests

`make check` runs the upstream suite. The book runs it as an unprivileged
user with `su` and `chown`; CPS already builds as one, so neither is
needed.
