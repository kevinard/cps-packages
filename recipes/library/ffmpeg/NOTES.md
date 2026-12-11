# library/ffmpeg

- Upstream: https://ffmpeg.org/
- Releases: https://ffmpeg.org/releases/
- Source: FFmpeg's release archive.
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/multimedia/ffmpeg.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/ffmpeg

## Build

The recipe builds shared FFmpeg libraries and the `ffmpeg`, `ffplay`, and
`ffprobe` tools. It enables Intel VA-API and oneVPL, Vulkan and libplacebo,
ALSA and PulseAudio, subtitle rendering, and the packaged AV1, H.264, HEVC,
VP8, VP9, JPEG XL, JPEG 2000, WebP, MP3, Opus, and Vorbis libraries.
Optional libraries are selected explicitly for reproducible configuration.
FFmpeg requires Xlib, Xext and Xv when its X11 support is enabled.

## Tests

`make fate` runs the tests that generate or ship their inputs. The external
FATE sample archive and GPU-dependent tests are outside this run.
The test runner and fixture generators load the shared libraries from
the build directory.
