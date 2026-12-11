# library/geoclue

- Upstream: https://gitlab.freedesktop.org/geoclue/geoclue/-/wikis/home
- Releases: https://gitlab.freedesktop.org/geoclue/geoclue/-/tags
- Source: GitLab tag archive (upstream publishes no release tarball).
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/basicnet/geoclue2.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/geoclue

## Build

Meson with Arch's options: the service runs as the `geoclue` user (from
upstream's sysusers.d file, with the password locked as Arch's patch does,
here by a one-line sed), every location source on (Wi-Fi through BeaconDB,
3G, CDMA, modem GPS through ModemManager, NMEA over Avahi, compass through
iio-sensor-proxy, static and IP). The API docs are off (gtk-doc is not in
the tree). `/var/lib/geoclue`, the account's home, comes from tmpfiles.d.

Two packages: `library/geoclue` (libgeoclue, GIR, typelib, Vala API, D-Bus
interfaces) and `system/geoclue` (the service, demo agent and demos, unit,
D-Bus and polkit files).

`/etc/geoclue/geoclue.conf` holds the agent whitelist and per-app
permissions and is read only from `/etc`, so it ships there, preserved.
The demo agent, which answers authorization requests on desktops without
their own GeoClue agent, autostarts from `/etc/xdg/autostart`.

## Tests

None upstream.
