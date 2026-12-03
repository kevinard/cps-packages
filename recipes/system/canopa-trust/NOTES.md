# system/canopa-trust

- Upstream: this tree (https://github.com/kevinard/cps-packages)
- Releases: none; the file comes from Canopa's root key ceremony.
- Source: `tuf-root.json`, to be checked in next to the recipe.

The package installs the TUF root metadata of the Canopa package mirror
as `/etc/cps/tuf-root.json`.

## Build

The recipe is a template, `build.kdl.in`, because the root does not exist
yet. Once the key ceremony produces `tuf-root.json`, check it in, rename
the template to `build.kdl` (filling the `@ROOT_SIZE@` and
`@ROOT_SHA256@` placeholders) and run `tools/update-pins.sh`. Until then
`tools/build.sh` skips it. The version revision follows the root's
version.
