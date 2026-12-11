# library/libsoxr

- Upstream: https://sourceforge.net/p/soxr/wiki/Home/
- Releases: https://sourceforge.net/projects/soxr/files/
- Source: the project's SourceForge release files.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libsoxr

## Build

Arch's options (OpenMP, PFFFT, the libsamplerate-compatible `libsoxr-lsr`
bindings) except `-DWITH_AVFFT=OFF`: FFmpeg's FFT would make a cycle with
`library/ffmpeg`, which links libsoxr. `CMAKE_POLICY_VERSION_MINIMUM=3.5`
lets current CMake accept the old `cmake_minimum_required`.

## Tests

`ctest` runs the resampling tests. Nothing is skipped.
