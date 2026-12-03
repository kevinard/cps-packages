# library/libevent

- Upstream: https://libevent.org/ and https://github.com/libevent/libevent
- Releases: https://github.com/libevent/libevent/releases
- Source: the GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/libevent.html

## Build

As the book does, the script points `event_rpcgen.py` at `python3`. The
recipe publishes `library/libevent` (the libraries and headers) and
`devel/libevent-tools` (`event_rpcgen.py`, which needs `devel/python`).

## Tests

`make verify` runs the regression suite with two tests excluded through
`REGRESS_ARGS`:

- `dns/initialize_nameservers` reads the host's `/etc/resolv.conf`, which
  the sandbox lacks.
- `dns/getaddrinfo_cancel_stress` races request cancellation against
  completion and fails when the machine is busy. It failed only in staged
  runs and passed in standalone builds.

The suite writes its details to a separate log, `TEST_OUTPUT_FILE`; on
failure the script prints the failing tests from it.

## Workarounds

The tests listen and connect on loopback and list interfaces with
`getifaddrs`, so the recipe allows `socket:inet`, `socket:inet6` and
`socket:netlink-route`.
