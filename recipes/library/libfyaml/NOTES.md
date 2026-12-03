# library/libfyaml

- Upstream: https://github.com/pantoniou/libfyaml
- Releases: https://github.com/pantoniou/libfyaml/releases
- Source: the GitHub release asset. `BLAKE3-1.4.1-LICENSE` is the
  `LICENSE` file of BLAKE3's `1.4.1` tag from raw.githubusercontent.com:
  libfyaml bundles BLAKE3 without its license text.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libfyaml.html

## Build

`--enable-static` builds the static archive because the upstream Check
suite calls private symbols and links the archive; the script deletes
every `.a` after installing. `--without-libclang` builds without the
optional libclang support. The build needs `devel/m4`.

The script installs the notices of the bundled xxHash (`xxhash.h`) and
BLAKE3 next to libfyaml's own license. The recipe publishes
`library/libfyaml` (the library, headers, section 3 man pages) and
`apps/libfyaml-tools` (`fy-tool` and its links, with section 1 man pages).

## Tests

`make check` runs the full suite.
