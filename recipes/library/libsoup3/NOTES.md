# library/libsoup3

- Upstream: https://gitlab.gnome.org/GNOME/libsoup
- Releases: https://download.gnome.org/sources/libsoup/
- Source: GNOME's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libsoup3

## Build

Arch's configuration, minus what the tree lacks:

- `-D ntlm=disabled`: NTLM authentication runs Samba's `ntlm_auth`, which
  meson must find at build time; Samba is not in the tree yet.
- `-D sysprof=disabled`: no libsysprof-capture.
- `-D autobahn=disabled`, as Arch: the WebSocket conformance suite needs
  an external server.

GSSAPI (Negotiate) uses MIT Kerberos. TLS comes from GIO, so the library
requires `apps/glib-networking`, and `tls_check` (on) verifies at build
time that a TLS backend is present. The gi-docgen reference is off.

## Tests

`meson test` runs; the tests serve HTTP on loopback, so the sandbox allows
inet sockets. The GnuTLS backend loads the packaged system CA store
before the TLS tests use their fixtures. The Apache-based tests are skipped by upstream when no
`httpd` is found, which is the case here.
