# library/perl-params-validate

- Upstream: https://metacpan.org/release/Params-Validate
- Releases: https://metacpan.org/dist/Params-Validate
- Source: CPAN, from the author's directory on `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-params-validate

## Workarounds

The installer writes the XS module's `.so` read-only, and CPS strips
binaries in place, so the script makes the installed `.so` files writable
(`chmod u+w`).
