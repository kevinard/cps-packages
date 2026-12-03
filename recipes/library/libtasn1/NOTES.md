# library/libtasn1

- Upstream: https://www.gnu.org/software/libtasn1/
- Releases: https://ftp.gnu.org/gnu/libtasn1/
- Source: ftpmirror.gnu.org, GNU's mirror redirector.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libtasn1.html
  (the header names no page)

## Build

As the book does, the script also installs the API reference with
`make -C doc/reference install-data-local`; it goes in the `doc` facet.
The recipe publishes `library/libtasn1` (the library, headers, Info
manual, section 3 man pages) and `apps/libtasn1-tools` (`asn1Coding`,
`asn1Decoding`, `asn1Parser` and their man pages).

## Tests

`make check` runs. The test scripts call `fgrep`; the recipe used to
create a private wrapper for it, and `build/minimal` now ships `egrep`
and `fgrep` wrappers instead.
