# library/gtk4-layer-shell

- Upstream: https://github.com/wmww/gtk4-layer-shell
- Releases: https://github.com/wmww/gtk4-layer-shell/releases
- Source: GitHub's archive of the `v1.3.0` tag.
- Arch: not in Arch's official repositories (AUR); configured like
  library/gtk-layer-shell.

Version 1.3.0 is upstream's latest release; the laptop does not run it
yet, but the group list asks for it.

## Build

Tests, introspection and Vala on; the reference documentation is off.
Besides `libgtk4-layer-shell`, upstream installs `liblayer-shell-preload`,
which `LD_PRELOAD`s layer shell into unmodified programs.

## Tests

`meson test` runs the integration tests against upstream's mock Wayland
server, and the smoke tests of the examples; no compositor is needed. The
script gives them a private `XDG_RUNTIME_DIR`. The mock server offers a
seat, so GTK compiles a keymap and needs the XKB data
(`system/xkeyboard-config`; without it every test crashes); the Python
smoke tests need `library/python-gobject`. The C smoke tests run examples that
Meson builds only with `-D examples=true`, which would also install
`gtk4-layer-demo`, so the script builds those three targets by name. Each smoke test kills its example
after one second and then checks that it had mapped its surface; under load
GTK takes longer than that to start, so the `sed` raises the limit to five
seconds.
