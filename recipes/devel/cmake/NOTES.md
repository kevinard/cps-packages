# devel/cmake

- Upstream: https://cmake.org/ (repository: https://gitlab.kitware.com/cmake/cmake)
- Releases: https://cmake.org/files/
- Source: cmake.org's release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/cmake.html

## Build

As the book does, the recipe drops `lib64` from `GNUInstallDirs.cmake`
and bootstraps with `--system-libs` (curl, expat, libarchive, libuv,
ncurses, zlib from the tree) but keeps the bundled jsoncpp, cppdap and
librhash (`--no-system-*`), which the tree does not package.

## Tests

The upstream suite runs with `ctest -j4` under `env -u DESTDIR`: CMake's
install step honors `DESTDIR`, and the tests install into their own trees.
Three tests are excluded:

- `RunCMake.FindPkgConfig`: the book documents it failing with pkgconf 3.
- `CTestTestUpload`: it submits to open.cdash.org, which the offline build
  cannot reach.
- `RunCMake.ParseImplicitLinkInfo`: its Cray fixtures expect
  `libquadmath.a` to be absent from `/usr/lib64`, where merged `/usr` has
  GCC's copy.

## License

CMake itself, KWIML and llpkgc are BSD-3-Clause. The bundled code that
`--system-libs` keeps: cppdap (Apache-2.0), jsoncpp (MIT, or public
domain), librhash (0BSD), rapidhash (MIT), the FreeBSD ELF headers in
`Utilities/cmelf` (BSD-2-Clause), and KWSys's `MD5.c` (Zlib).

Upstream installs no license file. The script installs `LICENSE.rst`
and the license files of the bundled code the binaries compile in
under `usr/share/licenses/cmake/`: what configure reports as "Using
bundled" (cppdap, jsoncpp, librhash, KWIML) and what has no system
option (KWSys, llpkgc, rapidhash). `cmelf` has no license file, so its
notice is the leading comment of `elf_common.h`, whose copyright list
covers the other two headers. MD5's zlib notice stays in the source;
the zlib license does not require it in binary distributions. The
other `Utilities/cm*` directories are unused: the system libraries
replace them, and `cmpdcurses` is for Windows.
