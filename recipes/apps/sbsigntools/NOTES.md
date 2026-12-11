# apps/sbsigntools

- Upstream: https://git.kernel.org/pub/scm/linux/kernel/git/jejb/sbsigntools.git/about
- Releases: the `v*` tags of that repository.
- Source: kernel.org cgit snapshot of `v0.9.5`, plus the `lib/ccan.git`
  submodule at its pinned commit b1f28e1 from Rusty Russell's ccan
  repository on GitHub (the source Arch uses), plus upstream commit 53922bc
  as `0001-Add-support-for-openssl-3-providers-and-building-without-engines.patch`
  (Arch cherry-picks it).
- Book: not in BLFS.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/sbsigntools

## Build

The recipe does what `autogen.sh` does without git: unpack the ccan
submodule, build the ccan subset with `create-ccan-tree`, and run Autotools
(with empty `AUTHORS` and `ChangeLog`, which autogen.sh writes from the git
log). `-fshort-wchar` as Arch passes it (the EFI headers use 16-bit wide
characters).

No manual pages: they are generated with help2man, which is not in the
tree, so `man1_MANS` is emptied on the make command lines.

## Tests

`make check` generates keys with the OpenSSL command-line tool, then
signs, attaches, detaches and verifies a test PE image.
The fixture specifies the output target so objcopy reads its ELF input
with the ELF backend.

## Workarounds

- `0001-...patch`: OpenSSL 4 has no ENGINE API; the patch builds without
  it and loads keys through the provider store API. Drop with the next
  release.
