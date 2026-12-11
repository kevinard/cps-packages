# library/libshout

- Upstream: https://gitlab.xiph.org/xiph/icecast-libshout
- Releases: https://downloads.xiph.org/releases/libshout/
- Source: Xiph.Org's release server. The tarball includes the
  icecast-common and m4 submodules that Arch clones separately.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libshout

## Build

Built with Ogg, Vorbis, Speex and OpenSSL (TLS). Theora support is
disabled: Theora video streaming is rarely used and it would make the
recipe wait for `library/libtheora`. `library/libshout` holds the library,
headers, `shout.m4` and the example sources under `/usr/share/doc`;
`apps/libshout-tools` holds the `shout` client.

## Tests

`make check` runs (upstream defines no tests).
