# devel/m4

- Upstream: https://www.gnu.org/software/m4/
- Releases: https://ftp.gnu.org/gnu/m4/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.14 (header comment)

## Build

Configured with `--disable-nls` and its own hardening flags
(`_FORTIFY_SOURCE=3`) rather than the common LFS-import flags; the reason
is not recorded.

## Tests

`make check` runs the upstream suite.

## Workarounds

Glibc declares `posix_spawn_file_actions_addchdir` through a header alias
to `addchdir_np`. Gnulib's symbol-only probe misses it and builds a
recursive replacement. The script compiles a small program against
`<spawn.h>` and, when it builds, presets
`ac_cv_func_posix_spawn_file_actions_addchdir=yes` (commit 928d282).
