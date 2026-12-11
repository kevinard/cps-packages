# library/libsmbclient

The Samba release tarball comes from the project's download server. Its
BLAKE2 checksum matches Arch's source pin.
[Samba releases](https://download.samba.org/samba/ftp/stable/) · [Arch recipe](https://gitlab.archlinux.org/archlinux/packaging/packages/samba)

The library provides the SMB client API and pkg-config metadata used by
GVfs. The command-line tools live in `apps/smbclient`. Both packages use
Samba's shared libraries, with the bundled TDB, tevent and LDB libraries
kept private to Samba. Authentication uses Canopa's MIT Kerberos. Waf
installs all build products to a staging directory. The recipe copies
over the client tools, shared libraries and LDB modules. The versioned
Samba-specific libraries are installed in `/usr/lib` so CPS can resolve
them for the client package.

The build checks that the linked client starts and reports the expected
version. Samba's integration suite provisions server processes and
domains and is outside the client build.
