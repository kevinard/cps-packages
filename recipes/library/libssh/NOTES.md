# library/libssh

- Upstream: https://www.libssh.org/ (repository: https://git.libssh.org/projects/libssh.git)
- Releases: https://www.libssh.org/files/
- Source: the project's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libssh

## Build

Arch's options: OpenSSL as the crypto backend, zlib compression,
`-DWITH_GSSAPI=OFF`. Arch's separate `libssh-docs` (Doxygen HTML) is
not built: the tree has no Doxygen.

## Tests

`-DUNIT_TESTING=ON` builds the cmocka unit tests (`library/cmocka`), and
`ctest` runs them. The client and server suites (`CLIENT_TESTING`,
`SERVER_TESTING`) are not built: they run a real sshd under
socket_wrapper, nss_wrapper and uid_wrapper, which the tree does not have.

## Workarounds

The recipe allows `socket:inet` for the server unit tests
(`torture_server_x11`, `torture_server_direct_tcpip`,
`torture_forwarded_tcpip_callback`), which run a libssh server and client
on 127.0.0.1:2222, and `socket:netlink-route` for
`torture_config_match_localnetwork`, which reads the interface networks
with `getifaddrs()` (only `lo` exists in the sandbox; the test accepts it).
