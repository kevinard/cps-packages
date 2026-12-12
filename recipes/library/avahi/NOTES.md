# library/avahi

- Upstream: https://avahi.org/ (repository: https://github.com/avahi/avahi)
- Releases: https://github.com/avahi/avahi/tags
- Source: GitHub's archive of the `v0.9-rc5` tag, as BLFS uses; upstream
  publishes no release tarball for the 0.9 candidates. `autogen.sh`
  generates `configure`.
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/basicnet/avahi.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/avahi

## Build

The recipe publishes `library/avahi` (libavahi-common, -client, -core,
-glib, -gobject, libdns_sd, headers) and `system/avahi` (avahi-daemon,
avahi-autoipd, avahi-dnsconfd, the command-line tools, the units, the
D-Bus policy and activation file, `/etc/avahi`).

Configured as Arch does, except:

- `--disable-gtk3`: the GTK 3 UI library and avahi-discover, bssh, bvnc
  (Arch's `avahi-gtk`) are not built.
- `--disable-python`: the Python module and avahi-bookmarks are not built;
  nothing in the tree uses them.
- `--disable-manpages`: the git archive has only the XML sources and the
  tree has no xmltoman.
- The privileged-access group stays upstream's default (`netdev`); Arch
  uses `network`. Neither exists in Canopa, so only root gets the
  privileged D-Bus calls (setting the host name).

As Arch's install-fixes patch does, the example `ssh.service` and
`sftp-ssh.service` go to `/usr/share/doc/avahi` instead of being
advertised, and `/usr/include/dns_sd.h` links the compat header.

`/etc/avahi` (`avahi-daemon.conf`, `hosts`, the autoipd and dnsconfd
action scripts, an empty `services/`) is preserved configuration:
avahi-daemon refuses to start without its configuration file.

## Accounts

`avahi.sysusers` creates the `avahi` account, which avahi-daemon and
avahi-autoipd drop privileges to. It owns no packaged file;
`avahi.tmpfiles` creates `/var/lib/avahi-autoipd` for it.

## Tests

`--enable-tests` and `make check` run the unit tests in `avahi-core`,
`avahi-common` and `avahi-compat-libdns_sd`.

## Services

The manifest declares `preset` for avahi-daemon.service and avahi-daemon.socket (system/avahi), so CPS applies the
distribution's preset policy when the package is installed. The policy
is default-off (`system/systemd`'s `99-default.preset`); the role and
hardware packages (`system/canopa-*`) enable units.
