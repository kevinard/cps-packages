# library/speex

- Upstream: https://www.speex.org/ and https://gitlab.xiph.org/xiph/speex
- Releases: https://downloads.xiph.org/releases/speex/
- Source: Xiph.Org's release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/speex.html#speex

The recipe publishes `library/speex` and `apps/speex` (`speexenc`,
`speexdec` and their manual pages). Speex's DSP library is
`library/speexdsp`, from its own tarball on the same book page.

## Tests

None: the book lists no upstream suite. The `testenc*` programs in
`libspeex/` are encoder demos, not tests.
