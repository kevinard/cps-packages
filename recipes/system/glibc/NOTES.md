# system/glibc

- Upstream: https://www.gnu.org/software/glibc/ and
  https://sourceware.org/git/?p=glibc.git
- Releases: https://ftp.gnu.org/gnu/glibc/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.5 (Glibc)

## Patches

- `0001-upstream-fix.patch` to `0070-upstream-fix.patch` and the nine
  `CVE-*.patch` files: the 71 commits of version 4 of LFS's upstream-fixes
  series for 2.44, backports from glibc's release branch, applied in the
  series' order. The security fixes are named by CVE (they fill the gaps
  in the numbering) and every header keeps its sourceware commit URL. All
  are upstream. `docs/lfs-migration.md` records the advisory audit behind
  them.
- LFS's `glibc-fhs-1.patch`, which moved nss_db's `/var/db` to
  `/var/lib/nss_db` and nscd's files to `/var/cache/nscd`, was dropped in
  2.44-5 (issue #14). nscd is not built, nothing uses nss_db, and the patch
  made `_PATH_VARDB` in `<paths.h>` differ from upstream and every other
  distribution.

## Build

Glibc is part of the compiler loop, so it requests `build/base`,
`devel/python`, `devel/bison` and `devel/perl` with `bootstrap=#true`;
see `docs/bootstrap.md`.

- `configure` installs into merged `/usr` (`--libdir=/usr/lib`,
  `--sbindir=/usr/bin`, `libc_cv_slibdir=/usr/lib`), turns off nscd and
  `-Werror`, and supports kernels from 5.10.
- Hardening, as on Arch, Fedora and Ubuntu (issue #27):
  `--enable-stack-protector=strong`, `--enable-bind-now` (full RELRO for
  glibc's own libraries and programs), `--enable-fortify-source` (glibc
  built with the highest `_FORTIFY_SOURCE` level the compiler supports)
  and `--enable-cet` (IBT and shadow stack markings; without them every
  process loses CET). Shadow stack stays opt-in at run time through the
  `glibc.cpu.x86_shstk` tunable.
- `--enable-systemtap` is off: it needs systemtap's `sys/sdt.h` in the
  toolchain, and nothing in the tree uses the probes yet.
- The script sets its own `CFLAGS`, `CXXFLAGS` and `LDFLAGS`, replacing
  build/sandbox's defaults: glibc cannot be built with LTO, and it sets
  `_FORTIFY_SOURCE` itself.
- `/etc/ld.so.conf` lists `/usr/lib` and includes `/etc/ld.so.conf.d`.
  `/etc/nsswitch.conf` uses `files systemd` for `passwd` and `group` and
  `files dns` for `hosts`.
- The script compiles a few locales into `/usr/lib/locale` with the
  staged loader and `localedef`: `C`, `en_US`, `fr_FR`, `de_DE`, `ru_RU`,
  `cs_CZ` and `el_GR` in UTF-8, and `en_US`, `fr_FR` and `de_DE` in
  ISO-8859-1. Why this set is not recorded.
- No package ships files under `/var`. `make install` puts nss_db's
  `Makefile` in `/var/db`; the script deletes it, since Canopa does not
  use nss_db.

## Tests

Upstream's suite runs only when the `FULL_TESTS` option is `1`, on a
suitably configured worker. By default the script checks that the staged
loader runs `/usr/bin/true` against the staged libraries. The
`test-installation` step of `make install` is replaced with an `echo`,
because it expects a live root.
