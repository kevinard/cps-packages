# library/perl-test-command

- Upstream: https://metacpan.org/release/Test-Command
- Releases: https://metacpan.org/dist/Test-Command
- Source: CPAN, from the author's directory on `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-test-command

## Build

The package requires `system/bash` for `/usr/bin/sh`: Test::Command runs
the commands it tests with Perl's `system`, which passes a command string
to the shell.
