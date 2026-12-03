# library/acl

- Upstream: https://savannah.nongnu.org/projects/acl/
- Releases: https://download.savannah.gnu.org/releases/acl/
- Source: download-mirror.savannah.gnu.org, Savannah's own download host.
- Book: LFS 13.1-systemd, section 8.27 (`docs/lfs-packages.tsv`)

## Build

ACL is part of the compiler loop (`docs/bootstrap.md`), so it requests
`build/base`, `devel/m4` and `devel/perl` with `bootstrap=#true`.

The recipe publishes `library/acl` (`libacl`, headers, docs and man
pages) and `system/acl-tools` (`getfacl`, `setfacl`, `chacl`).

## Tests

The build sandbox maps a single UID and GID, so tests that create ACL
entries for `root`, `bin`, `daemon` or use `su` cannot run. `make check`
runs only the seven upstream cases that work with the builder's identity
(`getfacl-lfs`, `getfacl-noacl`, `getfacl-recursive`,
`malformed-restore`, `restore`, `sbits-restore`, `utf8-filenames`).

The script then checks with the builder's UID that an ACL survives a
`getfacl` backup, `setfacl -b` and `--restore`, and that a default ACL on
a directory is inherited by a new file (`docs/lfs-migration.md`).
