# system/linux-firmware-other

- Upstream: https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git
- Releases: https://cdn.kernel.org/pub/linux/kernel/firmware/
- Source: kernel.org's release tarballs.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/linux-firmware

## Build

The linux-firmware release is split as Arch splits it, so a machine
installs only the firmware for its hardware. Each Arch package is a
recipe here:

- `system/linux-firmware-NAME` for amd, amdgpu, atheros, broadcom,
  cirrus, intel, liquidio, marvell, mediatek, mellanox, nfp, nvidia,
  qcom, qlogic, radeon, realtek and ti keeps the top-level entries of
  `/usr/lib/firmware` that its `keep=(...)` line matches: the globs of
  Arch's `_pick` call for that package (`intel` also takes `*/ish`).
- This recipe keeps the rest. Its `split+=(...)` lines repeat every
  split's `keep` line, and `tools/lint.sh` fails when the two drift.
  It fails the build when one entry is in two lists.
- `system/amd-ucode` installs `amd-ucode/` uncompressed (see its notes),
  so this recipe drops it.
- `system/linux-firmware` is a metapackage that requires Arch's default
  set: every split except liquidio, marvell, mellanox, nfp, qcom and
  qlogic.

One recipe per split rather than one recipe with several templates,
because collect patterns of one recipe's templates may not overlap and
the remainder (about 130 top-level entries) can't be enumerated.

`make install-zst` compresses every blob with zstd; the kernel needs
`CONFIG_FW_LOADER_COMPRESS_ZSTD` (system/kernel's `canopa.config`).
`make dedup`, which Arch runs on each package, needs rdfind and is not
run. Without GNU parallel the install compresses on one core; this
recipe compresses the whole tree, which takes over 20 minutes.

The split recipes compress only their own blobs. A first install at
`ZSTD_CLEVEL=1` lays out the tree; the split's entries are picked from
it, and every other blob is truncated in the source tree. The real
install at level 19 then has the same files and links as a full install,
and the split's blobs are byte for byte the same, since their sources
are untouched.

Every split ships `WHENCE` and its license texts in
`/usr/share/licenses/linux-firmware-NAME`, with Arch's list of files for
that package. Arch puts `WHENCE` in a `linux-firmware-whence` package;
here each split carries a copy. Licenses are `LicenseRef-linux-firmware`
(the terms in `WHENCE`) plus the SPDX licenses Arch names for the
package.

Links between splits: `qcom/` links some `wlanmdsp.mbn` and `wpss.mbn`
files to `ath10k/` and `ath11k/`, so `system/linux-firmware-qcom`
requires `system/linux-firmware-atheros`, as on Arch. No other link
crosses a split.

## Updating

For a new release, update every recipe that uses the tarball (the
splits, this one and `system/amd-ucode`) together, and compare Arch's
`_pick` lists and license lists with the `keep` lines. A pattern that
matches nothing is harmless; check that no new top-level entry matches
two splits (the build catches exact duplicates, not an `*/ish` entry
inside another split's directory) and that no new link crosses splits
without a `require`.

## History

The files of this and the other splits were in `system/linux-firmware`
up to its revision 20261124-2; its notes say how upgrades move them.
