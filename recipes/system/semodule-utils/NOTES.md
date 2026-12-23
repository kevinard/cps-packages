# system/semodule-utils

- Upstream: https://github.com/SELinuxProject/selinux
- Releases: https://github.com/SELinuxProject/selinux/releases
- Source: the per-component release asset, the same release as
  `library/libsepol`.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/semodule-utils

## Build

Plain `make`. The four tools link `libsepol.so`; they build `.pp` policy
modules from `checkmodule` output, the step between a module's source
and `semodule -i`.

## Tests

`make test` runs `tests/bad-data/run.sh` against the built tools, with
`checkmodule` (`devel/checkpolicy`) and `sefcontext_compile`
(`system/libselinux-utils`) from the toolchain. Three cases validate file
contexts against a binary policy and skip without one, so the script
compiles the tests' own `fixtures/base/minimal_base.conf` with
`checkpolicy` and passes it as `POLICY_FILE`. The cases for unreadable
input skip themselves only when run as root; the build runs as
`builder`, so they run.
