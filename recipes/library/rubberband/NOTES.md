# library/rubberband

- Upstream: https://www.breakfastquay.com/rubberband/ (repository: https://github.com/breakfastquay/rubberband)
- Releases: https://breakfastquay.com/files/releases/
- Source: the upstream release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/rubberband

## Build

Arch's choices, FFTW for the FFT and libsamplerate as the resampler, and
none of the plugins: the LADSPA, LV2 and Vamp plugin SDKs are not in the
tree, and the JNI library needs a JDK. Each disabled feature is turned
off explicitly so a toolchain change cannot add it silently, and
`-Ddefault_library=shared` leaves out the static library upstream also
builds. The recipe publishes `library/rubberband` and `apps/rubberband`
(`rubberband`, `rubberband-r3`, linked against libsndfile).

## Tests

`meson test` runs the Boost.Test unit tests. The stretcher suite can
exceed Meson's 30-second default when builds share the CPU, so the build
allows up to five minutes per suite.
