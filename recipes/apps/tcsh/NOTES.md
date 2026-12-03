# apps/tcsh

- Upstream: https://www.tcsh.org/
- Releases: https://astron.com/pub/tcsh/
- Source: astron.com, the download site the tcsh project points to.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/tcsh.html

## Build

The toolchain requests `build/autotools`: the test suite runs
`autom4te`.

As the book does, `csh` and `csh.1` are links to `tcsh`. The book's
personal prompt example ships as
`/usr/share/doc/tcsh-6.24.16/cshrc.example`. `/etc/shells` is not
written here: `system/login-shells` owns it for every alternative login
shell.

## Tests

`make check` runs the upstream suite.
