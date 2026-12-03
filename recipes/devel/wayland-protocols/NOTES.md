# devel/wayland-protocols

- Upstream: https://gitlab.freedesktop.org/wayland/wayland-protocols
- Releases: https://gitlab.freedesktop.org/wayland/wayland-protocols/-/releases
- Source: the release asset on freedesktop.org's GitLab.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/wayland-protocols.html#wayland-protocols

## Tests

`ninja test` runs the upstream suite. Meson runs with
`--wrap-mode=nodownload`, so it never fetches subprojects.
