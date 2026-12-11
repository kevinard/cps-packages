# library/libdovi

- Upstream: https://github.com/quietvoid/dovi_tool (the `dolby_vision`
  crate)
- Releases: https://github.com/quietvoid/dovi_tool/tags (`libdovi-X.Y.Z`)
- Source: GitHub's archive of the `libdovi-3.4.0` tag, and the crates.io
  package `dolby_vision-3.4.0.crate`, used only by `sources.sh`: it is the
  same crate with `Cargo.lock` at its root (byte-identical to
  `dolby_vision/Cargo.lock` in the tag), which `tools/cargo-vendor.sh`
  needs. The tag archive's root is dovi_tool, a different crate.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libdovi

## Build

`cargo cinstall` builds the C library (`libdovi`, `libdovi/*.h`,
`dovi.pc`) from `dolby_vision/`, as Arch does; the static archive is
removed. Used by libplacebo, FFmpeg and mpv for Dolby Vision metadata.

## Tests

`cargo test --all-features`, as Arch does. The tests read
`../assets/tests/`, so they run inside the dovi_tool tree.

## License

MIT. The library links the vendored crates statically, so the script
installs their license files under `usr/share/licenses/libdovi/vendor/`.
