# library/libmad

- Upstream: https://www.underbit.com/products/mad/
- Releases: https://sourceforge.net/projects/mad/files/libmad/
- Source: SourceForge's download host.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/libmad.html

## Patches

- `0001-libmad-0-15-1b-fixes-1.patch`: BLFS's patch, taken from Arch Linux.
  It fixes compilation on x86-64 and optimization issues in
  `configure.ac`. Its header says "Reported" upstream.

## Build

As the book does, the script replaces the obsolete `AM_CONFIG_HEADER`,
creates the files Automake insists on (`NEWS`, `AUTHORS`, `ChangeLog`),
runs `autoreconf -fi` (hence `build/autotools`), and writes the `mad.pc`
pkg-config file that libmad does not ship. It then makes every installed
directory mode 755; the reason is not recorded.

## Tests

None run: the book gives no test suite.
