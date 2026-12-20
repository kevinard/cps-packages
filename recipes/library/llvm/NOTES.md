# library/llvm

- Upstream: https://llvm.org/ and https://github.com/llvm/llvm-project
- Releases: https://github.com/llvm/llvm-project/releases
- Source: the project's GitHub release asset (the whole
  `llvm-project` source tree).
- Book: https://www.linuxfromscratch.org/blfs/view/svn/general/llvm.html

The recipe follows the BLFS development book, which moved to LLVM 23 (see
docs/blfs-migration.md); canopa-linux built 22.1.8.

## Patches

- `0002-llvm-027da639d255a4990d0d83262a5f66c0628a1438-tsan-glibc244.patch`:
  upstream commit 027da639, "[tsan] Calibrate jmp_buf pointer mangling".
  Glibc 2.44 moved the pointer guard out of the TCB, and TSan's hardcoded
  guard handling can no longer find the saved stack pointer in `longjmp`
  (`ThreadSanitizer: can't find longjmp buf`). The patch derives the
  mangling scheme at run time. Merged upstream after 23.1.0; canopa-linux
  carried it.

## Build

- LLVM with Clang and compiler-rt, as the book builds them: one shared
  `libLLVM` (`LLVM_BUILD_LLVM_DYLIB`, `LLVM_LINK_LLVM_DYLIB`), RTTI, FFI,
  the host, AMDGPU and BPF targets, PIE by default. AMDGPU is for Mesa;
  BPF is for `clang -target bpf`, which compiles systemd's and bpftool's
  BPF programs.
- `ENABLE_LINKER_BUILD_ID=ON` is not in the book: Clang then passes
  `--build-id` to the linker, so the compiler-rt runtimes it links have
  build IDs, which CPS needs to split their debug data.
- As the book does, Python shebangs are changed from `python` to
  `python3`, `FileCheck` is installed as a tool, and
  `/etc/clang/clang.cfg` and `clang++.cfg` set `-fstack-protector-strong`
  for Clang. The book installs those files before running the tests; the
  build root is read-only here, so they go only into `$DESTDIR`.
- lld is built with Clang (`LLVM_ENABLE_PROJECTS="clang;lld"`, #44), linked
  against the shared `libLLVM` like the other tools. It is GNU-compatible:
  it honours the tree's `-z relro -z now`, `--as-needed`,
  `-z pack-relative-relocs` and `--sort-common` (a no-op), and Clang and
  GCC always pass `--build-id`, so the flags in build/sandbox need no lld
  variant. A recipe opts in with `-fuse-ld=lld` (C and C++, GCC or Clang)
  or `-C link-arg=-fuse-ld=lld` (Rust), and requests `devel/lld`.
- Three packages: `library/llvm` (libraries, headers, Clang resource files,
  static archives in the `devel` facet), `devel/llvm` (programs,
  `/etc/clang`, `usr/libexec`, manual pages) and `devel/lld` (`ld.lld` and
  its other names), which needs only `library/llvm`, so a recipe that wants
  the linker does not pull in Clang, Git, Perl and Python. `devel/lld`'s
  files are explicit actions, which take precedence over `devel/llvm`'s
  `usr/bin/**`.

## Tests

None by default. `FULL_TESTS=1` runs `ninja -k0 check-all`, which takes
hours. canopa-linux ran `check-all` and accepted four failures that it
reviewed against the book; that check was not carried over.

## License

LLVM, Clang, lld and compiler-rt are under Apache 2.0 with the LLVM
exception, with older code also under the legacy NCSA license
(`LICENSE.TXT`); compiler-rt adds MIT as a third choice, so only
`library/llvm`, which holds the runtimes, carries that term. Code
compiled into the Support library adds `BSD-2-Clause` (xxHash),
`BSD-3-Clause` (the regex engine), `Unicode-DFS-2015` (`ConvertUTF`)
and `CC0-1.0 OR Apache-2.0` (BLAKE3); `MD5.cpp` is public domain. Only
the top-level licenses and `llvm/lib/Support` were checked file by file.
