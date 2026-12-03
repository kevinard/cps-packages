# library/efivar

- Upstream: https://github.com/rhboot/efivar
- Releases: https://github.com/rhboot/efivar/tags
- Source: GitHub's archive of the `39` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/efivar.html#efivar

## Patches

- `0001-efivar-39-upstream-fixes-1.patch`: BLFS's patch, from upstream
  pull request 292 (submitted). Glibc 2.43 adds `_Generic` macros that
  preserve pointer constness, and the resulting
  `-Wdiscarded-qualifiers` warnings fail efivar's `-Werror` build. The
  patch fixes the qualifiers.

## Build

The recipe publishes `library/efivar` (the libraries, headers and
section 3 man pages) and `system/efivar` (`efivar` and its man page).
Built with `ENABLE_DOCS=0`; the shipped man pages in `docs/` are
installed directly.

## Tests

Not run: the book warns that the suite writes firmware variables and can
make the system unusable.
