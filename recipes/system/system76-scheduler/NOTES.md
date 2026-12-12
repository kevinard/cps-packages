# system/system76-scheduler

- Upstream: https://github.com/pop-os/system76-scheduler
- Releases: https://github.com/pop-os/system76-scheduler/tags
- Source: GitHub's archive of the `2.0.2` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/system76-scheduler

## Build

The crates come from `system76-scheduler-2.0.2-vendor.tar.gz`, which
`sources.sh` writes with `tools/cargo-vendor.sh`. Arch builds through
`just`, which the tree does not package; the script runs the justfile's
`cargo build --release` and installs what its `install` recipe installs.
The justfile's lld linker flags are skipped (no lld in the toolchain).

The `pipewire` crate generates its bindings with bindgen, so the
toolchain has `devel/llvm` (Clang and libclang) and PipeWire's headers
(`library/pipewire`, from the audio group). `BINDGEN_EXTRA_CLANG_ARGS`
points libclang at Clang's resource headers (`stdbool.h`), which it does
not find on its own.

`EXECSNOOP_PATH` is baked in at build time: the daemon runs bcc's
`execsnoop` to see new processes. The tree has no bcc/libbpf-tools (Arch's
`bcc-libbpf-tools`), so the path is `/usr/bin/execsnoop`; while it is
missing the daemon logs a warning and does not monitor new processes in
real time (it still applies its rules on its periodic refresh).

The defaults go to `/usr/share/system76-scheduler` (`config.kdl` and
`process-scheduler/pop_os.kdl`), which the daemon reads before
`/etc/system76-scheduler`; Arch installs them in `/etc`. The D-Bus policy
goes to `/usr/share/dbus-1/system.d`.

## Tests

`cargo test --workspace`.

## License

system76-scheduler is MPL-2.0. The script installs the license files of
the vendored crates built into the binary under
`usr/share/licenses/system76-scheduler/vendor/`. The expression is the AND
of the crates' licenses, with MIT chosen where a crate offers it.

## Services

The manifest declares `preset` for com.system76.Scheduler.service, so CPS applies the
distribution's preset policy when the package is installed. The policy
is default-off (`system/systemd`'s `99-default.preset`); the role and
hardware packages (`system/canopa-*`) enable units.
