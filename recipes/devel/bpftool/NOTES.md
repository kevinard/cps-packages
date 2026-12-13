# devel/bpftool

- Upstream: https://www.kernel.org/ (`tools/bpf/bpftool` in the kernel
  tree); a standalone mirror with its own release numbers lives at
  https://github.com/libbpf/bpftool.
- Source: the kernel tarball `system/kernel` builds, from cdn.kernel.org.
- Book: none followed.

Built from the kernel tree rather than the standalone mirror, so it
matches `system/kernel` and needs no second source. `bpftool version`
reports its own number (7.8 for 7.3), derived from the bundled libbpf.

## Build

- The in-tree build links the kernel tree's libbpf statically, not
  `library/libbpf`; that is upstream's only supported way to build it
  from the kernel tree.
- Skeletons (`prog profile`, the PIDs in `prog show` and `map show`) are
  built with Clang's BPF target from `devel/llvm` against
  `devel/vmlinux-h`, since the sandbox has no `/sys/kernel/btf/vmlinux`.
  The script finds the header by glob: its path names the kernel release,
  which may be ahead of the published `devel/vmlinux-h` while both move.
  The script checks that `bpftool version` lists them.
- JIT disassembly is off. With LLVM it would link `libLLVM`, which then
  comes with every image that has bpftool; libbfd is GPL-3.0, which
  bpftool's licenses do not allow linking. `prog dump xlated` still
  works; `prog dump jited` does not.
- libcap is linked so bpftool can report missing capabilities.
- Installed in `/usr/bin` rather than upstream's `/usr/sbin`, with the
  bash completion and the man pages (built with `rst2man` from
  `library/python-docutils`).

## Tests

None run: the kernel's BPF selftests need a running kernel and root.
