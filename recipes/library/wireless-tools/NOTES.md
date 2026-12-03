# library/wireless-tools

- Upstream: https://hewlettpackard.github.io/wireless-tools/
- Releases: https://hewlettpackard.github.io/wireless-tools/ (version 29
  is the last release)
- Source: the project page's download link.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/wireless_tools.html#wireless_tools

The recipe publishes `library/wireless-tools` (libiw, its header, and the
section 5 and 7 manual pages) and `system/wireless-tools` (`iwconfig`,
`iwlist` and the other tools, with their section 8 pages).

## Patches

- `0001-wireless-tools-29-fix-iwlist-scanning-1.patch`: BLFS's patch,
  taken from Arch Linux (https://bugs.archlinux.org/task/15363). When a
  driver returns more scan results than fit, `iwlist scan` grew its
  buffer past 65535 bytes and then failed to print the network names; the
  patch stops growing the buffer at that limit. Marked "From Upstream".

## Build

There is no `configure`. `make install` takes `PREFIX` and `INSTALL_MAN`
pointing into `$DESTDIR`, and `LDCONFIG=:` keeps it from running
`ldconfig`.

## Tests

None: the book states there is no upstream suite. canopa-linux checked
the installed library by hand; those checks are not part of this recipe.
