# build/sandbox

- Upstream: none; a metapackage of this tree
- Releases: none; the version changes only with the recipe
- Source: none

The build environment, not a tool, and no recipe requests it.
`tools/bootstrap-worker.kdl` names it, so CPS adds
`environment "build/sandbox"` to every recipe it builds, and
`cps install --build-deps` leaves it out. No image installs it: its
`/etc` files would collide with the system's own.

The local sources are the whole package:

- `passwd`, `group` and `hosts` describe CPS's build identity: user and
  group 1000, `builder`, on the host `cps-build`, with loopback
  addresses for it. `nobody` owns the read-only files of the sandbox
  root. Test suites need these accounts and host names.
- `machine-id` is a fixed `/etc/machine-id`. GLib, D-Bus and Qt abort
  some tests without one. It is a constant so builds stay
  reproducible, and it exists only in the sandbox.
- `build-environment` sets `QUOTING_STYLE=literal`: Coreutils 9.12
  quotes what `env`, `printenv` and `stat` print, which upstream build
  and test scripts do not expect.
- It also sets the distribution's `CFLAGS`, `CXXFLAGS` and `LDFLAGS`
  (issue #26): Arch's `makepkg.conf` flags with `-flto=auto`, and `-g`
  as Arch's debug option adds it (issue #36). CPS reads each value
  literally, so `CXXFLAGS` repeats `CFLAGS`. CONTRIBUTING.md, "Compiler
  flags", has the policy.

`stage0/seed.sh` publishes the same files for stage 1. Every build runs
in this environment, `build/minimal`'s included, so the recipe requests
`build/base` with `bootstrap=#true`, like the compiler loop
(`docs/bootstrap.md`).
