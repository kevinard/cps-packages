# system/fprintd

- Upstream: https://fprint.freedesktop.org/
- Releases: https://gitlab.freedesktop.org/libfprint/fprintd/-/tags
- Source: GitLab tag archive (upstream publishes no release tarball), plus
  upstream commit ec2a995c as
  `0001-tests-fprintd-fix-tests-to-use-new-GLib-version.patch` (Arch
  cherry-picks it).
- Book: not in BLFS.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/fprintd

## Build

Meson with the PAM module in `/usr/lib/security`; man pages with pod2man.
No API docs (gtk-doc is not in the tree). Prints live in `/var/lib/fprint`,
created by `StateDirectory=` in `fprintd.service`.

`/etc/fprintd.conf` only selects the default file storage, which fprintd
also uses when the file is missing, so it ships in `/usr/share/doc/fprintd`.

Enabling `pam_fprintd.so` is a PAM configuration choice left to the image.

## Tests

`meson test` under python-dbusmock with libfprint's virtual devices.

## Workarounds

- The PAM module tests (`tests/pam`) are removed: they need pam_wrapper,
  which is not in the tree.
- `0001-tests-fprintd-...patch`: the daemon tests raise `GLib.GError` from
  bytes, which current PyGObject rejects. Drop with the next release.
