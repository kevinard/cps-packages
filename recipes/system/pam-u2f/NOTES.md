# system/pam-u2f

- Upstream: https://developers.yubico.com/pam-u2f/
- Releases: https://developers.yubico.com/pam-u2f/Releases/
- Source: Yubico's release tarball (Arch builds the signed git tag with
  CMake).
- Book: not in BLFS.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/pam-u2f

## Build

The release's configure script, with the module in `/usr/lib/security`.
The tarball carries rendered manual pages, so asciidoc is not needed;
`--disable-man` skips regenerating them and the recipe installs the shipped
ones.

Arch also ships a drop-in for `polkit-agent-helper@.service`; the tree's
polkit uses the setuid helper instead, so it does not apply.

Enabling the module is a PAM configuration choice (`/etc/pam.d`), left to
the image.

## Tests

`make check`.
