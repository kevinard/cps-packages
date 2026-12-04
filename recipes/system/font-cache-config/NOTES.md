# system/font-cache-config

- Upstream: https://www.linuxfromscratch.org/blfs/
- Releases: https://www.linuxfromscratch.org/blfs/downloads/
- Source: the BLFS 13.1-systemd HTML book tarball, for the MIT notice
  that the package installs.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/TTF-and-OTF-fonts.html

The package keeps the Fontconfig cache in the image instead of under
`/var`. It installs:

- `/usr/libexec/canopa/fc-cache`, a wrapper that runs
  `fc-cache --system-only` with a private configuration
  (`/usr/share/font-cache-config/generation-fonts.conf`) that scans
  `/usr/share/fonts` and writes to `/usr/lib/fontconfig/cache`;
- `/etc/fonts/conf.d/00-canopa-font-cache.conf`, which points Fontconfig
  at that cache directory.

The manifest's `font-cache` trigger runs the wrapper whenever files under
`/usr/share/fonts` change and owns `/usr/lib/fontconfig/cache` as its
output.

## Build

canopa-linux ran the wrapper at build time against VM-only inputs. That
call is gone: the trigger generates the cache on the installed system.
The font packages (`apps/cantarell-fonts`, `apps/dejavu-fonts`) lost
their run-time dependency on this package to break a cycle in the BLFS
import, so images that need the cache install it explicitly
(`docs/blfs-migration.md`).

## Tests

None: there is no upstream suite.

## License

The wrapper and configuration follow the book's instructions, which BLFS
licenses as MIT (`mit.html`, installed). Revisions up to 13.1-2 also
installed the book's fonts page under `usr/share/doc`; it was dropped
because the book's prose is CC-BY-NC-SA-2.0 and nothing used the copy.
