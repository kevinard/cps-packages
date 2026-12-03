# library/libstatgrab

- Upstream: https://libstatgrab.org/ and https://github.com/libstatgrab/libstatgrab
- Releases: https://github.com/libstatgrab/libstatgrab/releases
- Source: the GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libstatgrab.html

## Build

The recipe publishes `library/libstatgrab` (the library, headers,
documentation, section 3 man pages) and `apps/libstatgrab-tools`
(`statgrab`, `saidar`, the MRTG helper scripts and section 1 man pages).

## Tests

`make check` runs.

## Workarounds

The network interface tests query interfaces through an IPv4 socket, so
the recipe allows `socket:inet`.
