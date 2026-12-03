# library/libsass

- Upstream: https://github.com/sass/libsass
- Releases: https://github.com/sass/libsass/tags
- Source: GitHub's archive of the `3.6.6` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/sassc.html
  (the book builds libsass on the sassc page)

## Build

The tag archive has no `configure`, so the script runs `autoreconf -fi`
(hence `build/autotools`). It also has neither Git tags nor a `VERSION`
file, so `LIBSASS_VERSION=3.6.6` supplies the version, the variable
upstream's build supports for this. The script then makes every installed
directory mode 755; the reason is not recorded.

## Tests

None run: the book prescribes no test target, and the optional suites
need Ruby, minitest and sass-spec, which the release does not include.
