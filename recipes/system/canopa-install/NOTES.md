# system/canopa-install

- Upstream: https://github.com/kevinard/canopa-install
- Releases: none yet. The recipe pins a commit of `main`; use a release's
  archive once there is one.
- Source: GitHub's archive of that commit.

It runs on the live medium that `canopa-tools iso` writes, and reads the
packages to install from the medium's `/install`.

It creates the keys for Secure Boot with `apps/sbctl`, but offers that only if
the medium also installs `apps/sbctl`, which signs later kernels.

## Build

The crates come from `canopa-install-64eec61e13-vendor.tar.gz`, which
`sources.sh` writes with `tools/cargo-vendor.sh`. To move to another commit,
change it in `build.kdl` and `sources.sh`, raise the revision, set `epoch` to
its commit time, and run `tools/canopa-tools.sh update-pins`.

## Tests

`cargo test` runs the unit tests. `tests/vm.py` installs in a virtual machine,
repairs the result with `canopa-install enter` and boots it; it needs KVM and an
ISO, so run it by hand.

## License

canopa-install is MIT. The expression adds the crates' licenses, reduced: MIT
is offered by almost all of them, `kdl` and `miette` are Apache-2.0 only, and
`unicode-ident` adds Unicode-3.0. The script installs their license files under
`usr/share/licenses/canopa-install/vendor/CRATE/`.
