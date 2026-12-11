# library/webrtc-audio-processing-1

- Upstream: https://gitlab.freedesktop.org/pulseaudio/webrtc-audio-processing
- Releases: https://freedesktop.org/software/pulseaudio/webrtc-audio-processing/
- Source: freedesktop.org's release directory.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/webrtc-audio-processing-1

The 1.x series is parallel-installable with 2.x (different library and
pkg-config names). PipeWire's echo-cancel module builds against it.

## Patches

- `0001-fix-build-with-gcc-15.patch`: adds `#include <cstdint>` to two
  headers that use fixed-width integers without it, which GCC 15 rejects.
  Arch's patch for 1.3; upstream fixed the same code in
  e9c78dc4712fa6362b0c839ad57b6b46dce1ba83 for the 2.x series only.

## Build

`-Dcpp_std=c++17`, as Arch does, to match abseil-cpp's C++ standard.
The build uses Canopa's abseil-cpp. The package also requires it
explicitly because the WebRTC pkg-config metadata refers to
`absl_base` even when ELF scanning finds no Abseil dependency.

## Tests

`meson test` runs (the release defines no tests).
