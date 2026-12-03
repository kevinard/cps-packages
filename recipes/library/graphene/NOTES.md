# library/graphene

- Upstream: https://github.com/ebassi/graphene
- Releases: https://download.gnome.org/sources/graphene/
- Source: GNOME's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/graphene.html#graphene

## Build

The release tarball bundles the muTest sources that Graphene's C suite
uses. Meson runs with `--wrap-mode=nodownload` and
`--force-fallback-for=mutest-1`, so it builds that bundled copy instead
of looking for a system muTest or downloading one.

## Tests

`ninja test` runs the upstream suite after the install, including the
introspection tests through `library/python-gobject`.

canopa-linux ran the tests with a pytest observer and installed license
notices with helpers that existed only in its VM; both are gone.
