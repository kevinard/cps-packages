# library/libidn2

- Upstream: https://www.gnu.org/software/libidn/#libidn2
- Releases: https://ftp.gnu.org/gnu/libidn/
- Source: ftpmirror.gnu.org, GNU's mirror redirector.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libidn2.html
  (the header names no page)

## Build

The recipe publishes `library/libidn2` (the library, headers, Info manual,
translations, section 3 man pages, API documentation in the `doc` facet)
and `apps/libidn2-tools` (`idn2` and its man page).

## Tests

`make check` runs.
