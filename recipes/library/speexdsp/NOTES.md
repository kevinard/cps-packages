# library/speexdsp

- Upstream: https://www.speex.org/ and https://gitlab.xiph.org/xiph/speexdsp
- Releases: https://downloads.xiph.org/releases/speex/
- Source: Xiph.Org's release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/speex.html#speex
  (the book builds Speex and SpeexDSP on one page; `library/speex` is the
  codec)

## Tests

None run: the book lists no upstream suite. canopa-linux checked the
installed resampler, preprocessor and echo canceller APIs by hand; those
checks are not part of this recipe.
