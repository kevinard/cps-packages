# apps/oo7

- Upstream: https://github.com/linux-credentials/oo7
- Releases: https://github.com/linux-credentials/oo7/releases
- Source: GitHub's archive of the `0.7.3` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/oo7

## Build

Arch cherry-picks upstream commit 74c4d54 ("Bump deps: Avoids an issue
with ashpd & oo7-portal"), which changes only `Cargo.lock`. The recipe
carries that `Cargo.lock` next to it (0.7.3's with the commit applied);
`sources.sh` passes it to `tools/cargo-vendor.sh`, which writes
`oo7-0.7.3-vendor.tar.gz` from it, and the script copies it into the
source. Drop it when a release includes the commit.

As in Arch, Cargo builds the workspace once, and meson installs the
daemon (`server`), the portal and the PAM module from `build-DIR`
directories whose `src` links to the workspace's `target`, so meson's
cargo targets find the build done. The script then installs `oo7-cli` and
`cargo-credential-oo7`. meson installs the user units, the D-Bus
activation files, the portal file and the daemon's translations;
`--libexecdir=lib` puts `oo7-daemon`, `oo7-daemon-login` and
`oo7-portal` in `/usr/lib`.

The recipe publishes two packages, where Arch ships one:

- `apps/oo7`: the daemon, portal, PAM module (`pam_oo7.so`) and tools.
- `library/python-oo7`: the Python bindings, a maturin wheel from
  `python/` (`devel/maturin`), installed with pip.

## Tests

`cargo test --workspace` without the Python bindings crate, which links
libpython. Arch runs no tests.

## License

oo7 is MIT. The script installs the license files of the vendored crates
built into the binaries under `usr/share/licenses/oo7/vendor/`. The
expression is the AND of the crates' licenses, with MIT chosen where a
crate offers it.
