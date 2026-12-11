# library/twolame

- Upstream: https://github.com/njh/twolame
- Releases: https://github.com/njh/twolame/releases
- Source: the release asset on GitHub.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/twolame

## Build

The release ships a generated `configure`, so the recipe does not run
`autoreconf` (Arch does, to refresh libtool). The library goes to
`library/twolame`, the `twolame` frontend (built with libsndfile) to
`apps/twolame`.

## Tests

`make check` runs `tests/test.pl`, so `devel/perl` is requested.
