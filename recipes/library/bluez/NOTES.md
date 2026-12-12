# library/bluez

- Upstream: https://www.bluez.org/ (repository: https://git.kernel.org/pub/scm/bluetooth/bluez.git)
- Releases: https://www.kernel.org/pub/linux/bluetooth/
- Source: the kernel.org release directory (prebuilt man pages included).
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/general/bluez.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/bluez

## Build

The recipe publishes `library/bluez` (libbluetooth, headers, pkg-config
file; PipeWire and other clients link it) and `system/bluez` (bluetoothd
in `/usr/libexec/bluetooth`, its unit and D-Bus policy, bluetoothctl,
btmon, the deprecated hci tools, hid2hci with its udev rule, the
mpris-proxy user unit, man pages).

Configured as Arch does, except:

- `--disable-obex`: obexd needs libical, which the tree does not have.
  Bluetooth file transfer is the feature lost.
- `--disable-mesh --disable-btpclient`: Bluetooth mesh and the BTP test
  client need ell (bundled) and json-c; nothing on the desktop uses them.
- `--disable-cups`: the Bluetooth printer backend.
- The upstream libexecdir (`/usr/libexec/bluetooth`) rather than Arch's
  `/usr/lib/bluetooth`.
- Arch also installs every test program from `tools/`; only the programs
  `make install` installs are packaged.

`/etc/bluetooth/{main,input,network}.conf` are moved to
`/usr/share/doc/bluez/examples`: bluetoothd uses built-in defaults when
they are missing, and the unit creates `/etc/bluetooth` and
`/var/lib/bluetooth` itself.

## Tests

`make check` runs the unit tests in `unit/`.

## Services

The manifest declares `preset` for bluetooth.service (system/bluez), so CPS applies the
distribution's preset policy when the package is installed. The policy
is default-off (`system/systemd`'s `99-default.preset`); the role and
hardware packages (`system/canopa-*`) enable units.
