# system/stunnel

- Upstream: https://www.stunnel.org/
- Releases: https://www.stunnel.org/downloads.html
- Source: upstream download directory
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/stunnel.html

## Build

The `stunnel` account (UID and GID 51) comes from a shipped `sysusers.d` file and `/var/lib/stunnel` from a `tmpfiles.d` file, both declared in the manifest, instead of the host `useradd` and `chown` the import carried (see `docs/accounts.md`). The service ships disabled through `90-canopa-stunnel.preset`. The default `/etc/stunnel/stunnel.conf` has no active service and expects a host certificate at `/etc/stunnel/stunnel.pem`; certificates are host secrets, so none is shipped.

## Tests

`make check` does not run. Its harness, `tests/maketest.py`, needs Python's `cryptography`, which the tree does not package yet.
