# library/xvid

- Upstream: https://www.xvid.com/
- Releases: https://downloads.xvid.com/downloads/
- Source: Xvid's download server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/xvid.html#xvid

## Build

The `sed` edits are the book's: they drop a `typedef int bool` from
`src/encoder.h`, make the install's `ln -s` overwrite existing links, and
comment out the install of the static library. The script then makes
`libxvidcore.so.4.3` executable and installs the docs and examples, as
the book does. `devel/nasm` assembles the x86 code.

## Tests

None run: the book gives no upstream test target. canopa-linux checked
the installed API by hand; those checks are not part of this recipe.
