# system/kbd

- Upstream: https://kbd-project.org/
- Releases: https://www.kernel.org/pub/linux/utils/kbd/
- Source: kernel.org's kbd directory, through cdn.kernel.org.
- Book: LFS 13.1-systemd, section 8.68 (Kbd)

## Patches

- `0001-kbd-2-10-0-backspace-1.patch`: LFS's patch. It makes Backspace
  send character 127 and Delete a well-known escape sequence in all i386
  keymaps. Its context was refreshed for kbd 2.10.0, where both Turkish
  maps use Backtab for Shift-Tab. Not submitted upstream.

## Build

As the book does, `resizecons` and its manual page are left out, `vlock`
is disabled (`--disable-vlock`), and the `docs/doc` tree is installed
into `/usr/share/doc/kbd-2.10.0`.

## Tests

`make check` runs the upstream suite.
