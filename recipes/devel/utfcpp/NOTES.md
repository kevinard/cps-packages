# devel/utfcpp

- Upstream: https://github.com/nemtrif/utfcpp
- Releases: https://github.com/nemtrif/utfcpp/tags
- Source: GitHub's archive of the `v5.0.0` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/utfcpp.html#utfcpp

## Build

Header-only. The tree is configured once as the book does, then again
with `UTF8CPP_ENABLE_TESTS=ON` to build the tests.

## Tests

`make test` runs the upstream suite.
