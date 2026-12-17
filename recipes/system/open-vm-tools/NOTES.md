# system/open-vm-tools

- Upstream: https://github.com/vmware/open-vm-tools
- Releases: https://github.com/vmware/open-vm-tools/releases
- Source: the release tarball attached to the `stable-13.1.10` GitHub
  release.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/open-vm-tools

The headless VMware guest tools: `vmtoolsd` with its service plugins (guest
info, time sync, power operations, quiesced snapshots, guest operations),
`vmhgfs-fuse` for shared folders, `vmware-vmblock-fuse`, and the command-line
tools. The X11/GTK3 desktop plugins (`vmware-user`) are disabled under Canopa's
Wayland-only policy (`--without-x --without-gtk3 --without-gtkmm3 --without-gtkmm4`).

## Patches

- `0001-gcc16-const-strchr.patch`: Arch's `0001-open-vm-tools-gcc16.patch`
  with its paths shortened for `-p1`. Casts the results of `strchr()` and
  friends where they are assigned to non-const pointers; glibc 2.43 and
  later return `const char *` for a const argument (C23), and GCC 16
  rejects the assignment. Not upstream.

Arch's other two patches change vgauth, which is not built here.

## Build

Configured headless (no kernel modules, udev rules in `/usr/lib`, FUSE 3, no
X11/GTK desktop plugins), with these differences from Arch:

- `--disable-vgauth`: VMware Guest Authentication (`VGAuthService`, SAML
  tokens for guest operations) needs xmlsec1, which is not packaged.
  Guest operations still authenticate with user name and password through
  PAM.
- `--disable-deploypkg`: guest customization from vCenter needs libmspack,
  which is not packaged.
- `--disable-containerinfo`, as Arch gets by not having gRPC.
- No API documentation (Doxygen) and no static libraries.

Arch's `libdnet`, `uriparser` and `icu` dependencies are not used:
open-vm-tools builds without libdnet on Linux, and this configuration uses
neither uriparser nor ICU.

The package requires iproute2, procps-ng and which for the
power-operation and network scripts and `vm-support`, as Arch does
(Arch's `lsb-release` is left out: guest info reads `/etc/os-release`).

## Files

- The units are Arch's `vmtoolsd.service` and
  `vmware-vmblock-fuse.service`, both conditioned on VMware
  virtualization; both declare `preset`.
- `/etc/vmware-tools` holds the power-operation scripts and
  `tools.conf.example`, preserved: vmtoolsd looks for them only there.
- `/etc/pam.d/vmtoolsd` uses this tree's `system-*` stacks instead of
  Arch's `system-services` (there is no such stack here, and libpam has no
  vendor directory).

## Tests

None run: upstream's tests are built only with CUnit, which is not
packaged.
