# system/sudo

- Upstream: https://www.sudo.ws/
- Releases: https://www.sudo.ws/dist/
- Source: upstream download directory
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/sudo.html

## Build

`make install` runs with `INSTALL_OWNER=` so it does not try to `chown` to root; the manifest sets the owners and the setuid mode of `usr/bin/sudo`. `--with-vardir=/var/lib/sudo` matches the shipped `tmpfiles.d` file, which creates `/var/lib/sudo` and `/run/sudo` on the system, so the staged `var` and `run` trees are removed. The recipe adds `/etc/sudoers.d/00-sudo` (`%wheel` may run anything) and a PAM file.

A `sed` rewrites `->length` accesses in `lib/iolog/hostcheck.c` to `ASN1_STRING_length()`; the reason is not recorded.

## Tests

`make check` runs. The sandbox allows `socket:netlink-route` because `check_net_ifs` lists the network interfaces.
