# devel/acpica

- Upstream: https://github.com/open-acpica/acpica
- Releases: https://github.com/open-acpica/acpica/tags
- Source: GitHub's archive of the release tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/acpica

`system/edk2-cloudhv` needs `iasl`, the ACPI compiler. The package has all
of upstream's user-space tools, as Arch's does.

## Build

- `NOWERROR=TRUE`, as Arch: upstream builds with `-Werror`, which newer
  compilers break.
- `INSTALLFLAGS="-m 755"`: the default strips the tools, which would leave
  their debug files empty.

## Tests

Upstream's ASL test suite (`tests/aslts`) is not run. The script does what
`tests/templates` is for: `iasl` writes a template of every ACPI table it
knows, compiles each, disassembles it, and compiles that to the same bytes.

Five templates are only compiled. CDAT and RSDP have no standard ACPI
header, so `iasl -d` does not recognize them, and IORT, NFIT and WPBT come
back with another length or checksum.
