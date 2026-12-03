# library/gsl

- Upstream: https://www.gnu.org/software/gsl/
- Releases: https://ftp.gnu.org/gnu/gsl/
- Source: ftpmirror.gnu.org, GNU's mirror redirector.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/gsl.html#gsl

## Build

The recipe publishes `library/gsl` (the libraries, headers, `gsl.m4`,
info and section 3 man page) and `apps/gsl` (`gsl-config`,
`gsl-histogram`, `gsl-randist`). The optional HTML manual is not built;
it needs Sphinx.

## Tests

`make check` runs the upstream suite.
