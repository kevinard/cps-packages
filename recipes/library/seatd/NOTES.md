# library/seatd

- Upstream: https://git.sr.ht/~kennylevinsen/seatd
- Releases: https://git.sr.ht/~kennylevinsen/seatd/refs
- Source: GitHub's archive of the `0.9.3` tag, from the author's GitHub
  mirror of the repository.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/seatd.html#seatd

## Build

Only libseat is built, with its logind and noop backends:
`-D server=disabled` leaves out the `seatd` daemon and
`-D libseat-seatd=disabled` the backend that talks to it.

## Tests

`meson test` runs.
