# library/fftw

- Upstream: https://www.fftw.org/
- Releases: https://www.fftw.org/download.html
- Source: fftw.org.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/fftw.html#fftw

## Build

As the book does, FFTW is configured, built, tested and installed three
times, for double, single (`--enable-float`) and long-double precision,
with threads. SSE2, AVX and AVX2 kernels are enabled for double and
single precision; long double has no SIMD support.

The recipe publishes `library/fftw` (the libraries, headers and info
manual) and `apps/fftw` (the `fftw-wisdom` tools and man pages).

## Tests

`make check` runs for each precision.
