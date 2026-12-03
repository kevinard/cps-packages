# library/wayland

- Upstream: https://wayland.freedesktop.org/ and
  https://gitlab.freedesktop.org/wayland/wayland
- Releases: https://gitlab.freedesktop.org/wayland/wayland/-/releases
- Source: the release tarball attached to the GitLab release.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/wayland.html#wayland

The recipe publishes `library/wayland` (the client, server, cursor and
EGL libraries, headers and protocol files) and `devel/wayland`
(`wayland-scanner`).

## Build

`-D documentation=false` skips the docs, as the book does.

## Tests

`ninja test` runs under `env -u XDG_RUNTIME_DIR`, as the book does.

## Workarounds

The test runner tries to ptrace itself to detect a debugger. The sandbox
blocks ptrace by default, so the runner concluded that a debugger was
attached and turned off its FD leak checks, and `sanity-test`, which
asserts that the checks are on, failed. The recipe allows
`syscall:ptrace`.
