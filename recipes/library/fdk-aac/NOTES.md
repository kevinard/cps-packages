# library/fdk-aac

- Upstream: https://github.com/mstorsjo/fdk-aac
- Releases: https://sourceforge.net/projects/opencore-amr/files/fdk-aac/
- Sources:
  - The release tarball from the opencore-amr project's SourceForge files.
  - `Sample01_4.wav` from media.xiph.org, the test sample that
    `test/run-test.sh` downloads.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/fdk-aac.html#fdk-aac

## Build

`--enable-example` builds the `aac-enc` example encoder, which the tests
use. The recipe publishes `library/fdk-aac` (the library, headers and
notices) and `apps/fdk-aac` (`aac-enc`).

## Tests

`test/run-test.sh` runs the upstream encode and decode test. The script
normally makes its mono input with `ffmpeg -ac 1` and checks the result's
MD5. The tree has no ffmpeg for this, so a short Python program computes
the same 16-bit downmix, `(left + right + 1) >> 1`, and writes the WAV
file; the upstream MD5 check still applies (commit 7746b38).
canopa-linux used a downmix it had generated itself.
