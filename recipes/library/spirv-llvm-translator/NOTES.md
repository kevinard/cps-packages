# library/spirv-llvm-translator

- Upstream: https://github.com/KhronosGroup/SPIRV-LLVM-Translator
- Releases: https://github.com/KhronosGroup/SPIRV-LLVM-Translator/tags
- Source: GitHub's archive of the `v23.1.2` tag (codeload endpoint).
- Source: GitHub's archive of SPIRV-Headers commit
  `575b6512579ebde466ed3dfc04e413439d14d95d`, the revision the release
  names in `spirv-headers-tag.conf`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/spirv-llvm-translator.html#spirv-llvm-translator.
  The version follows the BLFS development book (r13.1-712), with LLVM
  23.1.0; see `docs/blfs-migration.md`.

The recipe publishes `library/spirv-llvm-translator` (the library and
headers) and `devel/spirv-llvm-translator` (`llvm-spirv`).

## Build

The script checks that the SPIRV-Headers archive is the revision in
`spirv-headers-tag.conf` and builds against it through
`LLVM_EXTERNAL_SPIRV_HEADERS_SOURCE_DIR`, instead of the installed
`devel/spirv-headers`. Why it uses a private copy is not recorded.
`CMAKE_SKIP_INSTALL_RPATH=ON` follows the book.

## Tests

None run, as in the book. The optional lit suite needs LLVM's private
test tools (`llvm-lit`, `not`, `count`), and `devel/llvm` ships only
`FileCheck` of these. canopa-linux ran the suite with the tools of its
own LLVM build tree, which existed only in its VM; the recipe builds
without the lit tests rather than adding them to the LLVM package.

## License

`LICENSE.TXT` is NCSA. Some library files are Apache-2.0, and
`SPIRVLLVMUtil.h` is Apache-2.0 WITH LLVM-exception, so
`library/spirv-llvm-translator` lists all three.
`devel/spirv-llvm-translator` ships only `llvm-spirv`, which is NCSA.
