# system/greetd

- Upstream: https://sr.ht/~kennylevinsen/greetd/
- Releases: https://git.sr.ht/~kennylevinsen/greetd/refs
- Source: sourcehut tag archive, plus `greetd-0.10.3-vendor.tar.gz`, which
  `sources.sh` writes with `tools/cargo-vendor.sh` from `Cargo.lock`.
- Book: not in BLFS.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/greetd

## Build

Cargo, offline and `--locked`; man pages with scdoc. Two packages, as
Arch splits them: `system/greetd` (the daemon, its unit, account,
configuration, PAM policy, man pages) and `apps/greetd-agreety` (the text
greeter).

The `greeter` account (Arch's sysusers.d file: in the `video` group, shell
bash) runs the default greeter. `/etc/greetd/config.toml` (upstream's,
agreety on VT 1) and `/etc/pam.d/greetd` ship preserved: greetd reads its
configuration only from `/etc`, and the PAM policy sits with the tree's
other service files in `/etc/pam.d` (libpam would also read
`/usr/share/pam/pam.d`, its vendor directory, but no service uses it yet).
The PAM policy is the tree's `login` policy instead of Arch's
`system-local-login`: `auth include system-auth`, `account required
pam_nologin.so` and `account include system-account`, `password include
system-password`, `session include system-session`. The shared stacks
carry `pam_faillock`, `pam_env`, `pam_limits` and `pam_keyinit` (#31), so
the file no longer lists `pam_env` and `pam_limits` itself, and
`pam_nologin` moved from `auth requisite` to `account required`, as
Fedora's `login` has it. The greeter session falls back to the `greetd` PAM
service when there is no `greetd-greeter` one. Canopa's login integration
adds its own lines to `/etc/pam.d/greetd` (see apps/canopa).

## Tests

`cargo test` for the workspace.

## License

greetd is `GPL-3.0-only`. The binaries link the vendored crates
statically, so the script installs their license files under
`usr/share/licenses/greetd/vendor/CRATE/`. The expression adds what the
crates require: MIT (bytes, mio, nix, tokio), Apache-2.0 (rpassword; ryu
also offers it), Unlicense (enquote) and Unicode-DFS-2016 (unicode-ident).

## Services

The manifest declares `preset` for greetd.service, so CPS applies the
distribution's preset policy when the package is installed. The policy
is default-off (`system/systemd`'s `99-default.preset`); the role and
hardware packages (`system/canopa-*`) enable units.
