# library/gpm

- Upstream: https://www.nico.schottelius.org/software/gpm/ (repository: https://github.com/telmich/gpm)
- Releases: https://www.nico.schottelius.org/software/gpm/archives/
- Sources:
  - The release tarball from the maintainer's site.
  - `blfs-systemd-units-20251204.tar.xz` from linuxfromscratch.org, the
    book's own systemd units.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/gpm.html#gpm

## Patches

Both are BLFS's patches.

- `0001-gpm-1-20-7-consolidated-1.patch`: fixes build failures from glibc
  2.26 and GCC 10, and an ignored error when `gpm.h` is not yet in
  `/usr/include`. Some of the fixes are committed upstream, others
  pending.
- `0002-gpm-1-20-7-gcc15-fixes-1.patch`: upstream pull request 49
  (submitted, not merged), so gpm builds with C23 compilers such as
  GCC 15. The first patch changes the context of one hunk, so this patch
  is applied with patch's default fuzz, as the book applies it, rather
  than `--fuzz=0`.

## Build

`autogen.sh` regenerates the build system (hence `build/autotools`), and
`devel/bison` builds the `gpm-root` parser. `ac_cv_path_emacs=no` keeps
configure from looking for Emacs; the reason is not recorded.

As the book does, the static library is removed, `libgpm.so` links to
`libgpm.so.2.1.0`, and `gpm-root.conf` is installed. `gpm.service` and
`gpm.path` come from the book's units tarball and ship disabled.

The recipe publishes `library/gpm` (the library, headers, docs, info and
section 7 man page) and `system/gpm` (the daemon, tools, units and
`/etc/gpm-root.conf`).

## Tests

None: the package has no test suite.

## License

The code is GPL-2.0-or-later. The manual (`gpm.info` and the man
pages built from it) carries the old FSF documentation notice, which is
SPDX's Latex2e-translated-notice except that it names "the Free
Software Foundation" where SPDX's text says "the Foundation".
