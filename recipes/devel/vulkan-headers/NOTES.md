# devel/vulkan-headers

- Upstream: https://github.com/KhronosGroup/Vulkan-Headers
- Releases: https://github.com/KhronosGroup/Vulkan-Headers/tags
- Source: GitHub's archive of the `vulkan-sdk-1.4.363.0` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/vulkan-headers.html#vulkan-headers

## Build

The package also ships the XML registry and its Python generators, so it
requires Python and `library/python-pyparsing` at run time.

The license files are installed directly; canopa-linux copied them with a
helper that read a review file from its VM.

## Tests

`ninja test` runs the upstream suite under `env -u DESTDIR`: the
`integration.install` test installs into a test prefix, and the inherited
`DESTDIR` would move that install into the package.

## License

The headers are `Apache-2.0 OR MIT`; the registry files are Apache-2.0
(per `REUSE.toml`), and `registry/parse_dependency.py` is MIT.
