# system/wireplumber

- Upstream: https://gitlab.freedesktop.org/pipewire/wireplumber
- Releases: https://gitlab.freedesktop.org/pipewire/wireplumber/-/tags
- Source: GitLab's archive of the release tag (upstream publishes no
  tarballs).
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/multimedia/wireplumber.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/wireplumber

## Build

Configured like Arch: the tree's Lua 5.5 (`system-lua=true`, from
`library/lua`), systemd and libsystemd, the user service only. Two
differences:

- No GObject introspection (Arch's `libwireplumber` ships a typelib).
  With `introspection` enabled, WirePlumber's build requires Doxygen and
  Python lxml to annotate the GIR, and the tree has no Doxygen.
- No documentation (Sphinx and Doxygen).

Packages:

- `system/wireplumber`: the daemon, `wpctl`, `wpexec`, modules, Lua
  scripts, configuration under `/usr/share/wireplumber`, the systemd user
  units, translations, shell completions and the example configuration
  fragments in `/usr/share/doc/wireplumber`.
- `library/wireplumber`: `libwireplumber-0.5`, headers and the pkg-config
  file.

## Tests

`meson test` runs the whole suite, D-Bus tests included, with
`XDG_RUNTIME_DIR` pointing at a private directory. The tests start an
in-process PipeWire server and read `client.conf` from `system/pipewire`.
The tests run serially because they share runtime and state directories.
Warnings and errors stay visible without trace logging on the timed
Lua cases.
