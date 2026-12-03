# system/login-shells

- Upstream: none; Canopa packaging (https://github.com/kevinard/cps-packages)
- Releases: none; the content follows the book.
- Source: none; the script writes `/etc/shells`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/dash.html#dash,
  with the Tcsh and Zsh pages.

The package owns `/etc/shells`, the list each shell's book page adds
lines to, so one package owns the file. It lists `sh`, `bash`, `dash`,
`tcsh`, `csh` and `zsh`, and requires `system/bash`, `apps/dash`,
`apps/tcsh` and `apps/zsh`.

## Tests

None: there is no upstream suite. canopa-linux checked each entry against
an installed shell; that check is not part of this recipe.
