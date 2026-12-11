# library/lua

- Upstream: https://www.lua.org/
- Releases: https://www.lua.org/ftp/ (tests: https://www.lua.org/tests/)
- Source: lua.org's release and test-suite tarballs.
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/general/lua.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/lua

Lua 5.5.1, the version the BLFS development book and Arch's `lua`
package (on the laptop) carry. The assignment named 5.4; nothing in the
tree needs 5.4 (Arch builds WirePlumber against 5.5), so the recipe
follows the book.

## Patches

`0001-shared-library.patch` is the BLFS patch
(`lua-5.5.1-shared_library-1.patch`, originally from Arch): it builds
`liblua.so` next to the static library. Upstream rejected it.

## Build

`make linux-readline`, as Arch does, for line editing in the
interpreter. The script points `LUA_ROOT` in `luaconf.h` at `/usr`, as
Arch's `paths.patch` does, so `require` finds modules under
`/usr/share/lua/5.5` and `/usr/lib/lua/5.5`. Only the shared library is
installed (`TO_LIB`). `lua.pc` is the book's, also installed as
`lua5.5.pc`, `lua-5.5.pc` and `lua55.pc`, the names Arch provides, and
`lua5.5`/`luac5.5` link to the programs.

Two packages: `library/lua` (library, headers, `.pc`) and `devel/lua`
(`lua`, `luac`, their man pages and the HTML manual), like
`library/luajit`.

## Tests

`make test` runs the interpreter; then the basic test suite from
lua.org runs with the built interpreter (`lua -e "_U=true" all.lua`, as
the book describes).
