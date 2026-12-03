# system/coreutils

- Upstream: https://www.gnu.org/software/coreutils/
- Releases: https://ftp.gnu.org/gnu/coreutils/
- Source: ftp.gnu.org.
- Book: none followed. The LFS inventory maps LFS 13.1-systemd section
  8.61 (Coreutils) to this recipe, but the recipe predates the LFS import
  and builds its own way.

## Build

Coreutils is part of the compiler loop (`build/base`'s runtime closure),
so it requests `build/base` with `bootstrap=#true`; see
`docs/bootstrap.md`.

The programs are one multi-call binary with symlinks
(`--enable-single-binary=symlinks`). `arch`, `hostname`, `kill` and
`uptime` are installed from here, so `system/util-linux` disables its
`kill`. Translations, ACLs, capabilities, SMACK, SELinux, OpenSSL, GMP,
systemd and wtmpdb support are all off, and only the programs and manual
pages are installed (`install-exec install-man`); the reasons are not
recorded. `FORCE_UNSAFE_CONFIGURE=1` lets `configure` run as root; the
build sets hardening flags (`_FORTIFY_SOURCE=3`, full RELRO).

## Tests

None run.
