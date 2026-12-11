# library/libsecret

- Upstream: https://gitlab.gnome.org/GNOME/libsecret
- Releases: https://download.gnome.org/sources/libsecret/
- Source: GNOME's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libsecret

## Build

The recipe publishes `library/libsecret` (library, GIR, Vala API,
translations) and `apps/libsecret-tools` (`secret-tool` and its man page).
Crypto is libgcrypt, upstream's default. Arch also enables `-D tpm2=true`
(the local file backend sealing its key with the TPM); this recipe keeps
upstream's default off, since tpm2-tss is not in the tree yet. The gi-docgen
reference is off. Bash completion is skipped: the tree has no
bash-completion package.

## Tests

`meson test` runs with upstream's default `dbus` setup, which wraps each
test in `dbus-run-session`; the Python tests use python-dbus and PyGObject.
The JavaScript tests skip: the tree has no gjs.
