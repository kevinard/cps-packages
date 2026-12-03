# library/speexdsp

- Upstream: https://www.speex.org/ and https://gitlab.xiph.org/xiph/speexdsp
- Releases: https://downloads.xiph.org/releases/speex/
- Source: Xiph.Org's release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/speex.html#speex
  (the book builds Speex and SpeexDSP on one page; `library/speex` is the
  codec)

## Tests

None: the book lists no upstream suite. The `test*` programs in
`libspeexdsp/` are demos that read raw audio, not tests.
