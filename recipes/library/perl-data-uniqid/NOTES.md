# library/perl-data-uniqid

- Upstream: https://metacpan.org/release/Data-Uniqid
- Releases: https://metacpan.org/dist/Data-Uniqid
- Source: CPAN, the author's directory `authors/id/M/MW/MWX/` on
  `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-data-uniqid

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are `*.3pm`,
distinct from the `*.3` pages of Perl's core modules, which a dual-life
module would otherwise collide with.

The tarball has no license file; its `README` carries the copyright and
license statement, so the script installs it as the license text.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

## Tests

`test.pl` requires every octet of the hostname's IPv4 address to be
nonzero. The script runs the unchanged suite (`make test`, then
`prove -b -v test.pl`) inside `unshare --user --map-root-user --mount
--uts --net`: the namespace gets the hostname `canopa-uniqid-test`, a
bind-mounted `/etc/hosts` that maps it to `192.168.122.11`, and that
address on `lo`. `prove` needs `-b` to find the built module.

The toolchain requests `system/util-linux` (`unshare`),
`system/iproute2` (`ip`) and `devel/python` (`socket.sethostname`) for
this fixture.

## Workarounds

canopa-linux ran the fixture as root and the tests through `su builder`.
CPS builds run unprivileged, so the fixture now creates a user namespace
with `--map-root-user`, and the recipe allows `user-namespaces` and
`socket:netlink-route` (for `ip address add`).
