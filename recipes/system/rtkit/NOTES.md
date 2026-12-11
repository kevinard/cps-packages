# system/rtkit

- Upstream: https://gitlab.freedesktop.org/pipewire/rtkit
- Releases: https://gitlab.freedesktop.org/pipewire/rtkit/-/tags
- Source: GitLab's archive of the release tag (upstream publishes no
  tarballs).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/rtkit

## Patches

- `0001-lock-user-account.patch`: Arch's patch; the sysusers.d entry
  creates the `rtkit` account locked (`u!`), since nobody logs in as it.
  Not upstream.

## Build

`rtkit-daemon` goes to `/usr/libexec`, `rtkitctl` to `/usr/bin`. The
daemon is D-Bus activated (`org.freedesktop.RealtimeKit1.service`) and
runs as the `rtkit` account, which `usr/lib/sysusers.d/rtkit.conf`
creates; it owns no packaged files, so it is not in `docs/accounts.md`.
`apps/vim` is requested for `xxd`, which embeds the D-Bus introspection
XML; the tag archive has no pre-generated header.

## Tests

None run: `rtkit-test` needs a running daemon on the system bus, so the
installed tests are disabled (`-Dinstalled_tests=false`) as in Arch.
