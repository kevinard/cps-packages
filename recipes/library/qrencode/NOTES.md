# library/qrencode

- Upstream: https://fukuchi.org/works/qrencode/ and
  https://github.com/fukuchi/libqrencode
- Releases: https://github.com/fukuchi/libqrencode/tags
- Source: GitHub's archive of the `v4.1.1` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libqrencode.html#qrencode

The recipe publishes `library/qrencode` (libqrencode and its headers) and
`apps/qrencode` (the `qrencode` tool).

## Build

The tag archive has no generated `configure`, so the script runs
`sh autogen.sh` first. `--with-tests` builds the test programs. The
toolchain requests libpng for the `qrencode` tool's PNG output.

## Tests

`make check` runs after installation, as the book says.
