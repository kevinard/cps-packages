# devel/sassc

- Upstream: https://github.com/sass/sassc
- Releases: https://github.com/sass/sassc/tags
- Source: GitHub's archive of the `3.6.2` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/sassc.html#sassc

## Build

The tag archive has no `configure`, so the script runs `autoreconf -fi`
(hence `build/autotools`). It also has no Git tags or `VERSION` file to
derive the version from, so `SASSC_VERSION`, upstream's supported
variable, sets it.

## Tests

None: the book runs none and the release has no self-contained suite.
