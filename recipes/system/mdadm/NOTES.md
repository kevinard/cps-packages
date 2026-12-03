# system/mdadm

- Upstream: https://git.kernel.org/pub/scm/utils/mdadm/mdadm.git/ (also
  mirrored at https://github.com/md-raid-utilities/mdadm)
- Releases: https://git.kernel.org/pub/scm/utils/mdadm/mdadm.git/refs/tags
- Source: git.kernel.org's snapshot of the `mdadm-4.6` tag.
  git.kernel.org refused CPS's downloads while CPS sent no User-Agent, and
  the recipe briefly pinned md-raid-utilities' GitHub tag archive instead.
  Once CPS sent one, it moved back to the official snapshot with a new pin
  (the two tarballs differ) as revision 4.6-2.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/mdadm.html#mdadm

## Build

Besides the book's `make install` (with `BINDIR=/usr/sbin` and the udev
rules under `/usr/lib/udev`), the script runs `install-systemd`, so the
package also ships mdadm's monitoring units. The book installs no daemon
activation.

## Tests

None run: the book says the suite does not work, and it needs root to
build and assemble arrays. canopa-linux tested disposable arrays by
hand; that check is not part of this recipe.
