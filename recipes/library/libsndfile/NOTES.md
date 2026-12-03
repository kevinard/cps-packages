# library/libsndfile

- Upstream: https://libsndfile.github.io/libsndfile/ and https://github.com/libsndfile/libsndfile
- Releases: https://github.com/libsndfile/libsndfile/releases
- Source: the GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/libsndfile.html

## Build

As the book does, the script deletes the private `bool` enum from the
ALAC encoder and decoder sources before building. `configure` requires a
Python interpreter, so the toolchain requests `devel/python`.

The recipe publishes `library/libsndfile` (the library, headers and
documentation) and `apps/libsndfile-tools` (the `sndfile-*` tools and
their man pages).

## Tests

`make check` runs. As the book does, the script disables the Ogg Opus
cases of `tests/lossy_comp_test.c`: current Opus fails their old quality
expectations.
