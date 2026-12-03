# library/soundtouch

- Upstream: https://www.surina.net/soundtouch/
- Releases: https://www.surina.net/soundtouch/ (the download links)
- Source: the project's own download site.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/soundtouch.html#soundtouch

The recipe publishes `library/soundtouch` and `apps/soundtouch`
(`soundstretch`).

## Build

The script runs upstream's `./bootstrap` to generate `configure`, as the
book does, so the toolchain requests `build/autotools`.

## Tests

None run: the book lists no upstream suite. canopa-linux checked the
installed library and `soundstretch` by hand; those checks are not part
of this recipe.
