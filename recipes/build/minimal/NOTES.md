# build/minimal

- Upstream: none; a metapackage of this tree
- Releases: none; the version changes only with the recipe
- Source: none

The base of every toolchain theme: the shell, core utilities, text and
archive tools, `make` and `patch`, for recipes that need no compiler
(`CONTRIBUTING.md`, "Toolchains").

It also ships `egrep` and `fgrep` wrappers around `grep -E` and
`grep -F`: upstream build and test scripts still call them, and
`system/grep` no longer ships them. The script checks both wrappers and
that `make` and `patch` run.

The sandbox's `/etc` files used to live here; they moved to
`build/sandbox`: every system already has `/etc/passwd`, `/etc/group`
and `/etc/hosts`, so installing a theme on a real system was refused.
