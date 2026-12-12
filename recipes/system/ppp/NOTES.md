# system/ppp

- Upstream: https://ppp.samba.org/ (repository: https://github.com/ppp-project/ppp)
- Releases: https://download.samba.org/pub/ppp/
- Source: samba.org's release directory, which ships a generated `configure`
  and a detached signature.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/ppp

## Build

Arch's configure options: systemd notification, callback (CBCP) and
multilink. The release tarball needs no `autoreconf`. `--localstatedir=/var`
puts `connect-errors` in `/var/log/ppp` instead of autoconf's `/usr/var`;
`ppp.conf` (tmpfiles.d) creates that directory, and pppd makes
`/run/pppd` itself. The headers under `/usr/include/pppd` are the `devel`
facet; NetworkManager's PPP plugin builds against them.

`ppp@.service` is Arch's unit (`pppd call NAME` with sd_notify), with the
`/usr/bin` path. It is a template, so it declares no `preset`.

## /etc/ppp

pppd reads everything from `/etc/ppp`: `options`, the PAP and CHAP
secrets, `peers/NAME` and the `ip-up`/`ip-down` hooks, and it has no
vendor directory. The package ships only the empty `etc/ppp` and
`etc/ppp/peers` directories. Without `/etc/ppp/options`, pppd running as
root starts with its built-in defaults, which is what NetworkManager and
ModemManager use: they pass every option on the command line and handle
addresses and DNS through NetworkManager's pppd plugin.

Differences from Arch:

- No `/etc/ppp/options`, `ip-up`, `ip-down`, `ipv6-up`, `ipv6-down` or
  their `.d` hook scripts. Arch's `00-dns.sh` replaces `/etc/resolv.conf`
  with the peer's DNS servers, which would fight systemd-resolved. An
  administrator running pppd by hand writes these.
- `make install`'s `/etc/ppp/*.example` files, and upstream's
  `ipv6-up.sample`/`ipv6-down.sample`, go to
  `/usr/share/doc/ppp/examples`.

## Tests

`make check` runs the unit tests. `make check-integration` is not run:
it brings up pairs of pppd instances, which needs root and the kernel's
PPP driver.
