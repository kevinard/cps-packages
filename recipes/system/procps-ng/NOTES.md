# system/procps-ng

- Upstream: https://gitlab.com/procps-ng/procps
- Releases: https://sourceforge.net/projects/procps-ng/files/Production/
- Source: the SourceForge project's `Production` files, through
  `downloads.sourceforge.net`'s direct file path.
- Book: LFS 13.1-systemd, section 8.80 (Procps-ng)

The recipe publishes `library/procps` (libproc2, headers and `.pc` file)
and `system/procps-ng` (the tools).

## Build

`--disable-kill` leaves `kill` to `system/coreutils`, and the script
removes `uptime` and its manual page for the same reason.
`--enable-watch8bit` and `--with-systemd` follow the book.

## Tests

`make check` runs the upstream DejaGNU suite. The script fails the build
unless the summary reports at least one expected pass and no `FAIL`,
`ERROR`, `UNRESOLVED`, `XPASS` or unexpected results, so an empty run
cannot pass.
