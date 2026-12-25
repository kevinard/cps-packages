# Recipe conventions and policy

Every recipe follows these rules. `tools/check.sh` enforces the ones a
script can check; reviewers enforce the rest. The CPS manual explains the
formats: [build recipes](https://github.com/kevinard/cps/blob/main/docs/maintainer/builds.md),
[manifests](https://github.com/kevinard/cps/blob/main/docs/maintainer/manifests.md),
and [concepts](https://github.com/kevinard/cps/blob/main/docs/concepts.md).

## Layout and naming

- One recipe per directory: `recipes/CATEGORY/NAME/build.kdl`. Its
  manifest templates, patches, and config fragments live next to it and
  are pinned by digest.
- The directory names the package the recipe produces: `recipes/library/sqlite`
  builds `library/sqlite`. A recipe that publishes several packages is
  named after its primary one.
- Categories:

  | Category | Holds | Examples |
  | --- | --- | --- |
  | `system/` | The base OS: layout, runtime, init, kernel, core tools, CPS | `system/filesystem`, `system/systemd`, `system/cps` |
  | `library/` | Shared libraries other packages link against | `library/sqlite`, `library/libseccomp` |
  | `devel/` | Compilers, build systems, and other development tools | `devel/gcc`, `devel/meson` |
  | `build/` | Build metapackages that recipes request and no image installs | `build/base`, `build/meson` |
  | `apps/` | Everything else that users install | |

- Every package template names publisher `canopa`, and every toolchain pins
  `canopa` alone. Requests name no publisher: `tools/build.sh` sets each
  stage's publishers in its staged copy ([docs/bootstrap.md](docs/bootstrap.md)).
- A toolchain request is ordered: the recipe builds after the one that
  produces the package. When that would close a cycle, mark the request
  `bootstrap=#true` so it takes an earlier build, and make the recipe build
  without the package too, as stage 1 may not have it. `tools/check.sh`
  reports a cycle with each step.
- A recipe carries the package version in its `version` node, with the
  upstream version in `upstream-version`, and its templates omit `version`. The
  revision after the `-` starts at 1 and increases with every published
  change that does not change the upstream version, including a rebuild
  for a new toolchain. On a release branch a change appends the track
  instead, as in `1.4.0-2.2027.1`, and lands on main first; see
  [docs/tracks.md](docs/tracks.md).
- `epoch` is the upstream release time (`SOURCE_DATE_EPOCH`), not the time
  you wrote the recipe.

An unchanged published recipe keeps the toolchain catalog pins used for
that build. To rebuild it against an updated Canopa dependency, bump its
revision; adding an unrelated recipe does not replace its attestation.

## Toolchains

A recipe requests the `build/` metapackages that match how the software
builds, and names every other tool and library it uses. Several themes can
be combined; each requires `build/base`, so a recipe never lists `build/base`
next to one.

| Metapackage | Provides | For |
| --- | --- | --- |
| `build/minimal` | Shell, coreutils, sed, grep, gawk, find, diff, tar and the decompressors, make, patch | Recipes that copy prebuilt files or write text, with no compiler |
| `build/base` | `build/minimal`, GCC, binutils, glibc and Linux headers, pkgconf | C and C++, including `./configure && make` |
| `build/autotools` | Autoconf, Automake, Libtool, m4 | Recipes that regenerate `configure` |
| `build/meson` | Meson, Ninja | Meson |
| `build/cmake` | CMake, Ninja | CMake |
| `build/python` | Python, pip | Python modules; request the build backend (setuptools, flit-core, hatchling…) as well |
| `build/perl` | Perl | Perl modules |
| `build/rust` | Rust, Cargo | Cargo |

- Request what the build uses beyond its themes: `devel/gettext` when the
  package installs translations, `devel/texinfo` when it installs info
  pages, and `devel/perl`, `devel/python`, `devel/bison`, `devel/flex`,
  `devel/groff`, and so on when its build or tests run them. A tool that
  `configure` only probes for is the easy one to miss: without it, the
  feature is left out, and a template's `collect` rule usually fails.
- Do not list a package that a requested theme already provides.
- `build/minimal` also ships `egrep` and `fgrep` wrappers, which upstream
  scripts still call.
- Do not request `build/sandbox`. It holds `/etc/passwd`, `/etc/group`, and
  `/etc/hosts` for CPS's `builder` identity and the build environment
  defaults in `usr/lib/cps/build-environment` (`QUOTING_STYLE=literal` and
  the [compiler flags](#compiler-flags)).
  `tools/bootstrap-worker.kdl` names it as the build environment, so CPS
  adds `environment "build/sandbox"` to every recipe when it builds it, and
  `cps install --build-deps` leaves it out. A package that a user installs
  must never ship those files: they would collide with the system's own.
- The recipes of `build/base`'s own runtime closure, the compiler loop,
  request `build/base` and each tool outside the loop with `bootstrap=#true`,
  by name rather than through a theme; see
  [docs/bootstrap.md](docs/bootstrap.md#build-cycles).
- Builds default to UNIX sockets only. A recipe whose tests serve on
  loopback, or need another default restriction lifted, says so:
  `sandbox { allow "socket:inet" "socket:inet6" }`. CPS documents the names
  it accepts in its build manual.

## Compiler flags

Every build gets one hardened flag set as defaults from build/sandbox's
`usr/lib/cps/build-environment`: Arch's `makepkg.conf` flags with LTO and
its debug option (`-g`) on.

| Variable | Value |
| --- | --- |
| `CFLAGS` | `-march=x86-64 -mtune=generic -O2 -g -pipe -fno-plt -fexceptions -Wp,-D_FORTIFY_SOURCE=3 -Wformat -Werror=format-security -fstack-clash-protection -fcf-protection -fno-omit-frame-pointer -mno-omit-leaf-frame-pointer -flto=auto` |
| `CXXFLAGS` | `CFLAGS` plus `-Wp,-D_GLIBCXX_ASSERTIONS` |
| `LDFLAGS` | `-Wl,-O1 -Wl,--sort-common -Wl,--as-needed -Wl,-z,relro -Wl,-z,now -Wl,-z,pack-relative-relocs -flto=auto` |

- Use them. Do not export `CFLAGS`, `CXXFLAGS` or `LDFLAGS` to restate
  them, and add to them with `"$CFLAGS -foo"` rather than replacing them.
- A recipe that cannot be built with LTO appends `-fno-lto` to all three,
  and says why in `NOTES.md`. A recipe that must replace the set, such as
  Glibc and GCC, sets its own and says why.
- Meson recipes pass `--buildtype=plain`, so Meson adds no `-O3` or `-g`
  of its own on top, as Arch's `arch-meson` and Fedora's `%meson` do.
- Frame pointers are on, as on Arch, Fedora and Ubuntu, so `perf` and
  eBPF can walk stacks, at a cost of about 1 to 2%.
- `-g` is on, as on Arch, Fedora and Debian. CPS moves the DWARF into
  each package's `debug.symbols` facet, so the installed binaries stay the
  same size, and `cps repo debuginfod` serves it by build ID. It costs
  about 3 to 14% of build time and makes the debug files about 8 times
  larger (issue #36). A recipe whose install step strips binaries, as
  OpenSSH's does without `--disable-strip`, turns that off, or its debug
  files are empty.

A recipe gets the flags when it is next built: build/sandbox is the
build environment, not a toolchain request, and `tools/build.sh --stage
self` rebuilds only recipes whose text changed. Recipes that still
restate the old LFS flags (`-O2 -fstack-protector-strong`, `-Wl,-z,relro,-z,now`)
or pass `--buildtype=release` move to the defaults when they are next
changed.

## Pins

A recipe pins everything it reads: the toolchain catalog and trust root of
each toolchain publisher, each manifest template, and each source by size
and SHA-256. Do not edit digests by hand:

- After editing a template, a patch, or a source URL, run
  `tools/update-pins.sh recipes/CATEGORY/NAME`. It downloads missing
  sources to `.cache/distfiles` and runs `cps recipe repin --manifests
  --local-sources --sources .cache/distfiles`, the equivalent of
  `updpkgsums`.
- Toolchain pins in committed recipes are the all-zero digest until an
  official `canopa` catalog is published; `tools/build.sh` sets them in its
  staged copy for each stage. Never commit pins of a
  catalog signed with a local throwaway key.
- `tools/check.sh` runs `cps recipe repin --check`, which fails when a
  pin no longer matches the file it pins.
- Every source lists its HTTPS URLs as `url` children, unless it is checked
  in next to the recipe. CPS tries them in order and follows up to 10
  redirects that stay on HTTPS, so GitHub release assets work.
- Download from where upstream says to: its release server, forge, or
  release page. A mirror upstream endorses is fine (`ftp.gnu.org` and
  `ftpmirror.gnu.org`, `download.savannah.gnu.org`). Use a trusted third
  party, such as the LFS and BLFS mirrors or Debian's archive, only when
  upstream publishes no tarball over HTTPS, and say why in the recipe's
  notes. Never use a mirror that merely happens to carry the file.

## Notes

Each recipe directory has a `NOTES.md` that records why the recipe is the
way it is: where its source comes from and where to look for new releases,
what each patch does, the build and test choices that differ from
upstream's defaults, and the workarounds the sandbox or the tree needs.
Comments in `build.kdl` say what a line does; the notes keep the reasoning
and the history. `NOTES.md` is not pinned, so editing it never rebuilds a
package. Update it in the same change as the recipe.

```markdown
# CATEGORY/NAME

- Upstream: project home page or repository
- Releases: the page or directory to check for new versions
- Source: where the recipe downloads from, and why there
- Book: the LFS or BLFS page the recipe follows, if any

## Patches
## Build
## Tests
## Workarounds
```

Leave out a section that has nothing to say. `Patches` names each patch
file: what it changes, why the package needs it, and whether upstream has
it. `Build` covers configure options, disabled features, extra toolchain
requests and package splits that a reader would not expect. `Tests` says
what runs and what is skipped, deselected or not run, and why.
`Workarounds` covers sandbox and toolchain limits: no network, a read-only
root, an empty `/sys`, triggers that do not run in build toolchains.

## Manifests, facets, and packages

Follow CPS's rule of one mechanism per problem (`docs/concepts.md` in CPS):

| Use | When |
| --- | --- |
| **Facet** | Optional content inside one package that adds no dependencies: headers, `.so` links and `pkg-config` files (`devel`), manual pages (`doc.man`), info pages (`doc.info`), other docs (`doc`), translations (`locale.LANG`), debug files (`debug.symbols`). |
| **Separate package** | Content installed on its own, or with its own dependencies: a library that other programs link against and the tools that come with it, a plugin that needs another service. Publish it from the same recipe with a second `manifest`. |
| **Variant** | A mutually exclusive property of the image, such as `architecture`. |

- Use `collect` patterns and let CPS assign the built-in facets; write an
  explicit `facet=` only for content the built-in rules miss. Never make a
  `-dev`, `-doc`, or `-dbg` package.
- Every installed file belongs to exactly one package or matches a
  `discard` pattern with a reason. Discard only what no image should get,
  such as libtool `.la` files.
- Libraries ship in `/usr/lib` with a `DT_SONAME`, so CPS generates their
  `cap/elf/...` dependencies; never write those by hand. Declare
  `require "system/glibc"` in a package with dynamically linked
  executables: Glibc owns the program interpreter, which is not a library
  dependency. `system/elf-runtime` is a compatibility bundle for older images. Add a versioned `require` only for a real minimum version.
- Competing implementations of one command, such as `/usr/bin/sh`, use a
  mediated link (`mediate "usr/bin/sh" group="sh" priority=N`).
- Owners and groups are account names and default to `root`. Name another
  account (`group="tty"`) only when it is listed in
  [docs/accounts.md](docs/accounts.md); add it there first. Setuid and
  setgid bits go in an explicit `file` action, never through
  `make install`.

## No files under /var

`/var` is a shared Btrfs subvolume that outlives boot environments, so no
package ships anything beneath it: no `file`, `dir`, `symlink`, `hardlink`,
or `collect` under `var/`. `tools/lint.sh` checks the templates and
`tools/build.sh` checks every built manifest; CPS itself is gaining the
same check at publication.

- State directories, logs, caches, and spools are created by a
  `usr/lib/tmpfiles.d/NAME.conf` the package ships and declares with
  `tmpfiles "NAME.conf"`. Declared files may contain only `d`, `f`, and `L`
  rules; anything else runs at boot from `systemd-tmpfiles-setup.service`.
- Service accounts come from `usr/lib/sysusers.d/NAME.conf`, declared with
  `sysusers "NAME.conf"`. CPS runs the sysusers.d files a transaction
  installs before it writes files that name their accounts, so the ID can
  be dynamic; see [docs/accounts.md](docs/accounts.md).
- Configure builds so they do not install into `/var` at all (for example
  `-Dcreate-log-dirs=false` for systemd, `--disable-uuidd` for util-linux)
  instead of discarding what they install there.
- Defaults belong in `/usr` (`/usr/lib/NAME/`, `/usr/share/factory/`). Ship
  files in `/etc` only when the program cannot read a vendor default from
  `/usr`; they become preserved configuration.

## Services

Installing a package never decides whether its services run. The policy
is systemd presets, default-off as on Arch: `system/systemd` ends with
`disable *`, and the `system/canopa-*` role and hardware packages ship
`50-canopa-*.preset` files that enable units.

- Declare `preset "UNIT"` (with an explicit `file` action for the unit)
  for each unit that a role could enable, so CPS applies the policy when
  the package is installed. Template units (`foo@.service`) cannot be
  declared.
- Never ship a preset file from an ordinary package, and never ship
  enablement symlinks (`*.wants/`) for units an administrator may turn off.
- To enable a unit by default, add it to the preset of the role or
  hardware package that wants it, with a comment saying why.

## Patches and CVEs

- A patch is a checked-in source next to the recipe, applied in the script
  with `patch --batch --forward --fuzz=0 -p1`, so a patch that no longer
  applies exactly fails the build.
- Name a security fix after its identifier, `CVE-YYYY-NNNNN.patch`, one CVE
  per file. Name other patches `NNNN-short-description.patch`, numbered in
  application order.
- Every patch starts with a header: what it fixes, the upstream commit or
  bug it comes from, and whether it is upstream. Drop it when the upstream
  release includes it.
- A patch bumps the package revision.
- `.gitattributes` in the recipe directory keeps `git` from rewriting
  whitespace in unified diffs (see `recipes/system/busybox`).

## The CPS pin

CPS formats are unreleased and change in place, so this tree is written for
exactly one CPS commit, recorded in `cps.pin`. `tools/cps.sh` builds that
commit, and the `system/cps` package is built from it too.

To move to another commit:

1. Check what changed in the formats (`git log OLD..NEW -- docs/`) and
   update recipes and tools in the same change.
2. Run `tools/bump-cps.sh COMMIT` with `CPS_SOURCE` pointing at a checkout
   or URL that has the commit. It rewrites `cps.pin`, the version and epoch
   of `recipes/system/cps/build.kdl`, and its source pins.
3. Run `tools/build.sh` and `tools/check.sh`. Commit the bump with every
   change it needed, and say in the message which CPS changes motivated it.

Pin only commits that are on CPS's `main` branch, so the pin stays
fetchable; a branch commit is acceptable only while that branch is being
landed, and must be re-bumped to the merged commit.

`canopa-tools.pin` names the [canopa-tools](https://github.com/kevinard/canopa-tools)
commit that `tools/canopa-tools.sh` runs. Edit it to move to another one, and
check that its own `cps.pin` is not newer than this one.

## Reviews

A recipe change is reviewed as a whole: script, templates, patches, pins.
The recipe digest that `tools/build.sh` and `cps recipe repin` print is
what a publisher approves in the publish policy of a real repository.
