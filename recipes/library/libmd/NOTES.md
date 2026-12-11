# library/libmd

- Upstream: https://www.hadrons.org/software/libmd/ (repository: https://git.hadrons.org/cgit/libmd.git)
- Releases: https://libbsd.freedesktop.org/releases/
- Source: the release directory upstream links from its home page.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libmd

## Build

Plain `./configure --prefix=/usr --disable-static`. libbsd links against it.

## Tests

`make check` runs the digest test programs.
