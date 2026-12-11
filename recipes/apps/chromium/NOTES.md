# apps/chromium

The recipe builds Chromium from its lite source release. It builds GN
from the revision in Chromium's dependency list and pins Chromium's
matching Clang, Rust, libclang, TypeScript and esbuild as build inputs.
Node.js, Go, Python and the desktop libraries come from Canopa.
[Chromium source releases](https://commondatastorage.googleapis.com/chromium-browser-official/) · [Arch recipe](https://gitlab.archlinux.org/archlinux/packaging/packages/chromium)

**Not built yet.** On a 12-core, 30 GB builder it outgrows the worker
limits in `tools/bootstrap-worker.kdl` (4 hours, 20 GiB of RAM-backed
`/build`), which apply to every recipe. It waits for a larger builder or
a decision to raise those limits.

The patches carried by Arch accept the system Node.js version, use
Canopa's Python for GN actions and adapt Chromium to current glibc
seccomp and terminal headers. The browser uses GTK and enables PipeWire
screen sharing. The recipe uses an unprofiled release build without
ThinLTO, CFI or Widevine. It ships Chromium's sandbox helper and checks
the staged launcher's version.
