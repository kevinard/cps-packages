# library/libsepol

- Upstream: https://github.com/SELinuxProject/selinux
- Releases: https://github.com/SELinuxProject/selinux/releases
- Source: the per-component release asset of the SELinux userspace
  release. All SELinux recipes in this tree use the same release.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libsepol

## Build

Plain `make`, with `SHLIBDIR=/usr/lib` (upstream defaults to `/lib`).
One package, as on Arch: the library with its CIL compiler, headers,
`.pc`, the static archive (`devel` facet; checkpolicy, secilc and the
tests link it) and the `chkcon` and `sepol_*` query tools.
`-ffat-lto-objects` keeps regular code in `libsepol.a`, so a consumer
links it without LTO or with another compiler version. The man pages
for `genpolbools` and `genpolusers`, which upstream no longer builds,
are dropped.

The build flags come from the environment and replace upstream's default
`CFLAGS`, which add `-Werror` and a long warning list.

## Tests

`make test` runs the CUnit suite (`library/cunit`), without and with MLS,
and the conditional-count regression test. The suite links checkpolicy's
parser and runs `checkpolicy` from `../checkpolicy`, as in upstream's
repository, so the recipe also unpacks the checkpolicy tarball of the
same release and builds it against this tree's `libsepol.a`. The tests
compile at `-O0` with `-Werror`, where `_FORTIFY_SOURCE` warns, so they
build with it undefined.
