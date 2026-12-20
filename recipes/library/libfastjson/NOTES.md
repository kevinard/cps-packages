# library/libfastjson

- Upstream: https://github.com/rsyslog/libfastjson
- Releases: https://github.com/rsyslog/libfastjson/releases
- Source: rsyslog's download server, with the GitHub release asset as a
  fallback (the same file; upstream publishes its sha256 beside it).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libfastjson

## Build

Plain `./configure`, as Arch does. RDRAND hash seeding stays off (upstream's
default). Only `system/rsyslog` uses it.

## Tests

`make check` runs upstream's suite, including the fuzz-corpus replays.
