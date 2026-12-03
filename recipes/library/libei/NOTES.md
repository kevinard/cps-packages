# library/libei

- Upstream: https://gitlab.freedesktop.org/libinput/libei
- Releases: https://gitlab.freedesktop.org/libinput/libei/-/tags
- Source: GitLab's archive of the `1.6.0` tag. The munit test framework
  is GitHub's archive of commit `fbbdf14` of
  https://github.com/nemequ/munit, the commit canopa-linux checked out.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/libei.html

## Build

munit is unpacked into `subprojects/munit` and Meson runs with
`--wrap-mode=nofallback`, so nothing is downloaded. The script configures
with tests disabled, builds, then enables the tests and builds again, as
canopa-linux recorded. munit's subproject installs `libmunit.a`, which is
not libei's, so the script deletes it.

The recipe publishes `library/libei` (libei, libeis, liboeffis, headers)
and `apps/libei-tools` (the debugging tools).

## Tests

`ninja test` runs the C suites. The Python protocol tests need
`structlog` and `python-dbusmock`, which the tree does not package; the
script edits `test/meson.build` so those modules are optional instead of
required when tests are enabled, and the protocol tests are skipped.
Adding recipes for the two modules would turn them on.
