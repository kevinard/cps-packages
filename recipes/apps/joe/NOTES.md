# apps/joe

- Upstream: https://joe-editor.sourceforge.io/
- Releases:
  https://sourceforge.net/projects/joe-editor/files/JOE%20sources/
- Source: SourceForge's download mirrors, through the full
  `/project/...` path. The short `downloads.sourceforge.net/NAME/` form
  served an HTML page while CPS sent a `Referer` header on redirects.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/joe.html

## Build

As the book does, the script also installs the `stringify`, `termidx`
and `uniproc` utilities.

## Tests

None: the package has no test suite.
