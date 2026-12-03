# library/giflib

- Upstream: https://giflib.sourceforge.net/
- Releases: https://sourceforge.net/projects/giflib/files/
- Source: the project's SourceForge files.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/giflib.html#giflib

## Build

The recipe publishes `library/giflib` (`libgif`, its header, docs and
section 7 man page) and `apps/giflib` (the tools and their man pages).
The static `libgif.a` is removed.

## Tests

`make check` runs the upstream suite.
