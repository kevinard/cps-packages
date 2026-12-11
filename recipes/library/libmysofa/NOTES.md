# library/libmysofa

- Upstream: https://github.com/hoene/libmysofa
- Releases: https://github.com/hoene/libmysofa/releases
- Source: GitHub's archive of the release tag (the releases carry only
  Windows binaries). The archive is about 200 MB because it includes the
  test SOFA files.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libmysofa

## Build

Shared library only (`BUILD_STATIC_LIBS=OFF`). The default HRTF files go
to `/usr/share/libmysofa`.

## Tests

Not run: `BUILD_TESTS=OFF`. The suite needs CUnit and Node.js (it
compares `mysofa2json` output with `json-diff.js`), neither of which is in
the tree. `mysofa2json` is only built with the tests, so it is not
packaged either.
