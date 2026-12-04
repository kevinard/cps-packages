# library/aspell

- Upstream: https://aspell.net/
- Releases: https://ftp.gnu.org/gnu/aspell/
- Source: ftp.gnu.org.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/aspell.html#aspell

## Build

The recipe publishes `library/aspell` (the libraries, headers, data,
translations and documentation) and `apps/aspell` (the programs and their
man pages).

As the book does, `/usr/lib/aspell` links to `aspell-0.60`, the HTML
manuals are installed, and the `ispell` and `spell` wrapper scripts go to
`/usr/bin`. No dictionary is included.

## Tests

Upstream's standalone suite in `test/` runs (`make -C test`; it is not
wired to `make check`). It configures and installs a private static
aspell under `test/inst`, builds the English dictionary into it, and
runs the sanity, Markdown filter, suggestion, wide-character and C++
warning tests. Its Makefile downloads `aspell6-en-2018.04.16-0.tar.bz2`
with curl; the recipe pins that file from ftp.gnu.org and copies it in.

The suite configures the source out of tree, which `configure` refuses
once the tree itself is configured, so it runs before the main build.
`DESTDIR` is unset for it, since its private installs would otherwise
land in the package. Its Perl scripts need `devel/perl`, and
`filter-test`'s `use autodie qw(:all)` needs IPC::System::Simple
(`library/perl-ipc-system-simple`). The dictionary's `configure` finds
`aspell` and `prezip-bin` with `which` (`apps/which`).
