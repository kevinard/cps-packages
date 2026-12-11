# library/wavpack

- Upstream: https://github.com/dbry/WavPack
- Releases: https://github.com/dbry/WavPack/releases
- Source: the release asset on GitHub, which upstream links from
  https://www.wavpack.com/downloads.html.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/wavpack

## Build

`--disable-asm` as Arch does: the x86 assembly carries no CET/IBT markers
and no `.note.GNU-stack`. The library goes to `library/wavpack`, the
programs and their man pages to `apps/wavpack`.

## Tests

`make check` runs `cli/fast-tests`.
