# library/libmbim

- Upstream: https://gitlab.freedesktop.org/mobile-broadband/libmbim
- Releases: https://gitlab.freedesktop.org/mobile-broadband/libmbim/-/tags
- Source: GitLab's archive of the `1.34.0` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libmbim.html

## Build

Bash completion and man pages are off (`-D bash_completion=false
-D man=false`); the reason is not recorded. The recipe publishes
`library/libmbim` (the library, headers, GIR and typelib) and
`apps/libmbim-tools` (`mbimcli`, `mbim-network` and `mbim-proxy`).

## Tests

`ninja test` runs.
