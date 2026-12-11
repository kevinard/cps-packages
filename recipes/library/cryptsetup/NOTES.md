# library/cryptsetup

- Upstream: https://gitlab.com/cryptsetup/cryptsetup
- Releases: https://www.kernel.org/pub/linux/utils/cryptsetup/
- Source: kernel.org, where upstream publishes its release tarballs.
- Book: https://www.linuxfromscratch.org/blfs/view/svn/postlfs/cryptsetup.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/cryptsetup

## Build

Configured like Arch: OpenSSL crypto backend (which also provides
Argon2), no static library, no SSH token plugin. `--disable-asciidoc`
installs the man pages shipped in the release instead of generating them.

The recipe publishes `library/cryptsetup` (libcryptsetup, headers,
translations) and `system/cryptsetup` (the tools and man pages). It installs
both license texts with the OpenSSL exception from `docs/licenses/`.

## Tests

`make check` runs the suite. Tests that need root, device-mapper access,
or the optional `jq` command skip themselves in this toolchain.
