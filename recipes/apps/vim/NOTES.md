# apps/vim

- Upstream: https://www.vim.org/ (repository: https://github.com/vim/vim)
- Releases: https://github.com/vim/vim/tags
- Source: GitHub's archive of the `v9.2.1351` tag, through the direct
  codeload endpoint first: CPS refused redirected URLs when the LFS
  recipes were converted (`docs/lfs-migration.md`).
- Book: LFS 13.1-systemd, section 8.74 (`docs/lfs-packages.tsv`)

## Build

Vim is at 9.2.1351, past the security advisory minimum 9.2.1346, as
canopa-linux's LFS advisory continuation moved it
(`docs/lfs-migration.md`). As LFS does, `SYS_VIMRC_FILE` is
`/etc/vimrc`, `vi` and `vi.1` are links to Vim, and `/etc/vimrc` is
the book's.

`make install` runs with `-j1`: the upstream manual install targets
write overlapping aliases.

## Tests

The upstream suite needs a PTY and network access, so it does not run.
Instead the script edits a file in batch mode (substitution, a Unicode
insert, a write) and compares the output with the expected text.
