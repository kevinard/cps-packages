# system/sudo-rs

- Upstream: https://github.com/trifectatechfoundation/sudo-rs
- Releases: https://github.com/trifectatechfoundation/sudo-rs/releases
- Source: GitHub's archive of the `v0.2.16` tag, as Arch builds from the
  tag. The release assets `sudo-0.2.16.tar.gz` and `su-0.2.16.tar.gz`
  are prebuilt binaries, not sources. `sudo-rs-0.2.16-vendor.tar.gz` is
  written by `sources.sh` with `tools/cargo-vendor.sh` from the tag's
  `Cargo.lock` (libc and glob).
- Book: not in BLFS.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/sudo-rs

## Build

A drop-in replacement for `system/sudo` (#17), as CachyOS packages it:
`/usr/bin/sudo` (setuid root through the manifest), `visudo`, `sudoedit`
(a link to `sudo`, which checks its name) and the manual pages under the
classic names, with `exclude "system/sudo"`. Arch instead installs
`sudo-rs`, `visudo-rs` and `su-rs` beside `sudo`. `system/sudo` stays the
default in the role packages, `docs/laptop-packages.tsv` and the build
toolchains; nothing requires `system/sudo` by name, so an image opts in by
listing `system/sudo-rs` instead.

Cargo, offline and `--locked`, with the default features. `pam-login`
stays off: it makes `sudo -i` use a `sudo-i` PAM service, which this tree
does not have (classic sudo uses `sudo` for both). `apparmor` and
`gettext` stay off: the tree has no AppArmor, and system/sudo is built
without NLS too. Only the `sudo` and `visudo` binaries are built: `su`
comes from `system/util-linux-login` (#16).

sudo-rs creates its timestamp directory, `/var/run/sudo-rs/ts`, itself,
so no tmpfiles.d file ships. It reads `/etc/sudoers-rs` when that exists
and `/etc/sudoers` otherwise.

## Configuration

The `/etc` files are those of `system/sudo`, preserved:

- `/etc/pam.d/sudo` and `/etc/sudoers.d/00-sudo` (`%wheel` may run
  anything, `secure_path`) are byte for byte the same, with the same
  modes (0644 and 0440).
- `/etc/sudoers` (0440) has the same rules as classic sudo's default file
  (`root ALL`, the `secure_path` and `visudo` `env_keep` defaults,
  `@includedir /etc/sudoers.d`) without its pages of commented examples,
  which name options sudo-rs does not implement.

The scripts of both recipes write these files; change them together.

## Swapping sudo and sudo-rs

`exclude` makes the two packages mutually exclusive, so a swap removes one
and installs the other in one transaction. CPS hands each preserved path
that both ship over to the new owner (manifests.md, "preserved
configuration ... across upgrades and ownership transfers";
`src/plan.rs`): a file the administrator never edited takes the new
package's version, and an edited one keeps its local contents, with the
new vendor version staged under `/usr/lib/sysimage/cps/config-updates/`
when it differs. So local rules in `/etc/sudoers` and `/etc/sudoers.d`
survive the swap in either direction. Files that only classic sudo ships
(`sudo.conf`, `sudo_logsrvd.conf`, `sudoers.dist`) are removed with it,
or kept as retained configuration if they were edited.

Removing `system/sudo` in one transaction and installing `system/sudo-rs`
in a later one does not transfer anything: an edited `/etc/sudoers` stays
behind as retained configuration of `system/sudo`, and the install stops
with "unmanaged path already exists" until it is moved away. Swap in one
transaction.

## Tests

`cargo test --locked --offline`: upstream's unit tests, in the dev
profile as Arch's `check()` runs them. Six tests are skipped, because
they assume a real system:

- `test_unix_user`, `test_unix_group` and `test_get_user_and_group_by_id`
  look up a `daemon` user and group; the sandbox's `passwd` and `group`
  have only root, builder and nobody.
- `secure_open_is_predictable` and `test_tzinfo` expect `/etc/hosts` and
  a zoneinfo directory to pass sudo-rs's ownership check (owned by uid 0,
  not group- or world-writable); files in the sandbox are not owned by
  uid 0.
- `test_build_run_context` switches user and group ids and fails to
  switch them back (`setresuid` is not permitted unprivileged).

The `test-framework` directory (compliance and end-to-end tests in Docker
containers) is a separate workspace and does not run.

## License

`Apache-2.0 OR MIT`, and so are libc and glob, the two crates linked in;
their license files are installed under
`usr/share/licenses/sudo-rs/vendor/CRATE/`.
