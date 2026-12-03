# system/glibc

- Upstream: https://www.gnu.org/software/glibc/ and
  https://sourceware.org/git/?p=glibc.git
- Releases: https://ftp.gnu.org/gnu/glibc/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.5 (Glibc)

## Patches

- `0002-glibc-fhs-1.patch`: LFS's patch. It replaces glibc's `/var/db`,
  which is not part of the FHS, with `/var/lib/nss_db` for nss_db and
  `/var/cache/nscd` for nscd. Not applicable upstream. Applied first.
- `0001-upstream-fix.patch` to `0070-upstream-fix.patch` and the nine
  `CVE-*.patch` files: the 71 commits of version 4 of LFS's upstream-fixes
  series for 2.44, backports from glibc's release branch, applied in the
  series' order. The security fixes are named by CVE (they fill the gaps
  in the numbering) and every header keeps its sourceware commit URL. All
  are upstream. `docs/lfs-migration.md` records the advisory audit behind
  them.

## Build

Glibc is part of the compiler loop, so it requests `build/base`,
`devel/python`, `devel/bison` and `devel/perl` with `bootstrap=#true`;
see `docs/bootstrap.md`.

- `configure` installs into merged `/usr` (`--libdir=/usr/lib`,
  `--sbindir=/usr/bin`, `libc_cv_slibdir=/usr/lib`), turns off nscd and
  `-Werror`, and supports kernels from 5.10.
- `/etc/ld.so.conf` lists `/usr/lib` and includes `/etc/ld.so.conf.d`.
  `/etc/nsswitch.conf` uses `files systemd` for `passwd` and `group` and
  `files dns` for `hosts`.
- The script compiles a few locales into `/usr/lib/locale` with the
  staged loader and `localedef`: `C`, `en_US`, `fr_FR`, `de_DE`, `ru_RU`,
  `cs_CZ` and `el_GR` in UTF-8, and `en_US`, `fr_FR` and `de_DE` in
  ISO-8859-1. Why this set is not recorded.
- No package ships files under `/var`. `glibc-state.conf` (tmpfiles.d)
  creates `/var/lib/nss_db` at boot. nss_db's `Makefile` moves to
  `/usr/share/factory/var/lib/nss_db/`, and `glibc-factory.conf` copies
  it into place with a `C` rule. That file is not declared with
  `tmpfiles`, since declared files may hold only `d`, `f` and `L` rules,
  so it runs at boot from `systemd-tmpfiles-setup.service`.

## Tests

Upstream's suite runs only when the `FULL_TESTS` option is `1`, on a
suitably configured worker. By default the script checks that the staged
loader runs `/usr/bin/true` against the staged libraries. The
`test-installation` step of `make install` is replaced with an `echo`,
because it expects a live root.
