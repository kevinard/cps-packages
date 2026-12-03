# library/perl-text-csv_xs

- Upstream: https://metacpan.org/pod/Text::CSV_XS
- Releases: https://metacpan.org/dist/Text-CSV_XS
- Source: CPAN, from the author's directory on `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-text-csv_xs

## Workarounds

The installer writes the XS module's `.so` read-only, and CPS strips
binaries in place, so the script makes the installed `.so` files writable
(`chmod u+w`).
