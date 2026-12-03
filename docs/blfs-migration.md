# Bringing the BLFS packages into this tree

[canopa-linux](https://github.com/kevinard/canopa-linux) builds the BLFS
13.1-systemd book by hand in a VM, on top of its LFS system. For each
package it records the build commands, a reviewed file list, the build
requirements, a source lock with SHA-256 digests, upstream test results, and
the ELF dependencies of what it published. All 593 packages of its BLFS
inventory are imported here as recipe drafts. The canopa-linux state used is
its working tree of 2026-11-27: `blfs/` is not committed there yet, so the
inventory is identified by its digest,
`b23ad8d9d2167ffe05a17c114351098d826a38ac69b69a237b9c56a15898d048`
(`blfs/13.1-systemd.tsv`).

When they were imported, none of these recipes had been built in this
tree. They had passed the offline checks only: every manifest and source
pin was checked against the local source cache, `cps recipe order` finds a
build order for the whole tree, `tools/lint.sh` passes, every script parses
with `bash -n`, and every patch applies to its archive without fuzz. Build
runs (`tools/build.sh --stage self`) validate them, as they did the LFS
import, and most are now built and published. The header comment
`Not built in this tree yet` dates from the import and is only a comment:
remove it when you next change a recipe that has built. Editing the header
changes the recipe, so a published version needs a revision bump.

[The inventory](blfs-packages.tsv) maps every canopa-linux package to its
recipe, the packages the recipe produces, and its version here.

## How the recipes were made

`tools/import-blfs.py CANOPA_LINUX` wrote them from canopa-linux's records.
It never replaces a recipe that does not carry its `Imported from
canopa-linux` header, even with `--force`, so curated recipes are safe. Use
it to import packages that canopa-linux adds later, then curate the result
by hand. Never regenerate a recipe after curating it. The importer still
copies the test environments canopa-linux generated; replace them as
[the test inputs](#test-inputs) describe.

- **Names.** canopa-linux names everything `system/NAME`. Here a package
  that ships shared libraries is `library/NAME`; Perl modules are
  `library/perl-NAME` and Python modules `library/python-NAME`, like the
  LFS ones. A library that also installs programs is split as the LFS import
  did: `library/NAME` keeps the libraries, headers, data, and documentation;
  a tools package keeps `usr/bin`, `usr/libexec`, sections 1 and 8 of the
  manual, systemd units, sysusers.d, tmpfiles.d, and shell completions. The
  tools package is `CATEGORY/NAME`, or `CATEGORY/NAME-tools` when the name
  starts with `lib`. The categories of programs and tools are listed in the
  importer; anything unlisted is `apps/`. 439 recipes are libraries, 93
  apps, 34 devel, 27 system; together they publish 715 packages.
- **Templates.** Collect patterns are derived from canopa-linux's reviewed
  file list, in merged-`/usr` paths, and are disjoint between the packages
  of one recipe. `etc/` files that canopa-linux preserved are collected with
  `preserve=#true`. Setuid files, files owned by an account, empty
  directories, triggers with an explicit handler file, and tmpfiles and
  sysusers declarations become explicit actions. Static archives,
  `gtk-doc`, GIR, and Vala API files get facets. Requirements that only
  name a linked library are dropped, since publication generates them.
- **Toolchain.** Every recipe requested `build/blfs`, which was `build/base`
  plus Autotools, gettext, Texinfo, groff, and `file`. Each recipe now
  requests the [`build/` themes](../CONTRIBUTING.md#toolchains) its script
  uses, gettext when it installs translations, Texinfo when it installs
  info pages, and the other tools its script calls.
  It also requests the build requirements canopa-linux recorded for the
  package and the providers of every library its published package linked.
- **Scripts.** The script keeps canopa-linux's recorded commands. Its VM
  staging, checksum checks, log recording, and the wrappers that ran steps
  as an unprivileged `builder` user become plain commands. The pure
  evidence helpers that existed only in the VM (input guards, declaration
  captures) are dropped. Build trees move from `/sources/blfs-build` to
  `/build`, test inputs that canopa-linux unpacked next to its sources move
  to `/build/blfs-*`, and its notes go to `/build/evidence`. A merged-`/usr`
  normalization runs at the end. Font packages delete the indexes that the
  `xorg-font-indexes` trigger of `apps/mkfontscale` generates.
- **Sources.** Each source is pinned to the bytes canopa-linux verified,
  with every HTTPS URL its source lock records. Book and canopa-linux
  patches are checked in, numbered, with an origin header. Small generated
  inputs, such as extracted license notices, are checked in as well.
  Patches that a script verified but never applied, such as MIT Kerberos's
  1.22.2 fixes that 1.22.3 already contains, are left out. `epoch` is the
  newest member time of the main archive.

Every checked-in patch was dry-run against its archive with `--fuzz=0`.
Applied in order, gpm's second patch needs fuzz on top of its first, as in
the book.
canopa-linux applied three with fuzz: the GLib, NSS, and GPT fdisk patches
were rebased onto the released sources after the import, and their headers
say so. Rerunning the importer would bring back the originals.

## Development book versions

On 2026-11-28 about 110 drafts moved to the versions of the BLFS
development book (r13.1-712), which its editors build together with the
LFS development book. Each recipe took the book's changes to its download,
patches, commands and required dependencies; releases newer than the book
are not taken. The notable ones:

- **LLVM 23.1.0**, with SPIRV-LLVM-Translator 23.1.2 and Mesa 26.2.7. The
  book archived libclc: Mesa builds its own `mesa_clc`, so `devel/libclc`
  is gone. Rust stays at 1.99.1, the version CPS needs; it accepts LLVM 21
  and later. The book has Rust 1.100.0.
- **Library renames** that need the libraries' users rebuilt: ICU 79
  (`library/boost`, `library/libxkbcommon`, `library/libxml2`,
  `library/xapian`, `library/xfsprogs`, `library/harfbuzz`,
  `library/libqalculate`), Graphviz 16 (`libcgraph.so.10`, `libxdot.so.5`;
  `library/vala`), FAAC 2.2, ntfs-3g, simdutf, and libjxl. None of these
  drafts is published yet, so their first build already uses the new
  libraries.
- **Rust tools** vendor their crates from each recipe's own `Cargo.lock`:
  the recipe's `sources.sh` runs `tools/cargo-vendor.sh`, which writes a
  reproducible archive (`devel/rust-bindgen`, `devel/cargo-c`,
  `devel/cbindgen`, `library/librsvg`).
- **x.org downloads** come from `https://xorg.freedesktop.org/archive/`,
  because `https://www.x.org/pub/` now redirects to plain HTTP, which CPS
  refuses.

Where a book checksum was wrong, the source was checked another way:
HTML-Parser 3.87 against CPAN's `CHECKSUMS`, and gpgmepp 2.2.0 by its
OpenPGP signature (the book repeats gpgme's MD5 sum for it).

## Test inputs

canopa-linux ran its test suites against inputs it generated: locked PyPI
wheels for the Python tests, some of them prebuilt binaries such as ruff,
mypy, and uv; old setuptools and flit-core wheels for two builds; Python's
cryptography for stunnel; archives of git checkouts; an aggregate of
libvpx's test vectors; and a downmix of fdk-aac's test sample. None of them
is used here. Every test input comes from the tree or from upstream:

- **Python tests** request the tree's pytest and plugins like any other
  toolchain package. Eight test dependencies were written for this:
  `library/python-pytest-mock`, `-pytest-asyncio`, `-pytest-rerunfailures`,
  `-freezegun`, `-dateutil`, `-testpath`, `-xmlschema`, and `-elementpath`.
  They are drafts too. Coverage reports are dropped. Tests that need
  hypothesis (it builds with maturin, which the tree lacks) or virtualenv
  are skipped, as each recipe says; pytest's own tests skip them with a
  checked-in patch.
- **pytest's build closure** (iniconfig, pathspec, pluggy, pygments,
  setuptools-scm, tomlkit, trove-classifiers, and vcs-versioning) requests
  pytest with `bootstrap=#true`, and setuptools-scm requests
  `library/python-build` the same way. The first build has neither and
  skips the tests; once canopa publishes pytest, the recipe is stale and
  `--bump-stale` rebuilds it with them (docs/bootstrap.md). poetry-core's
  tests need virtualenv, and hatchling's sdist ships only downstream
  tests that download packages, so neither runs tests.
- **charset-normalizer and roman-numerals** build with the tree's
  setuptools and flit-core, newer than their caps (`<82.1`, `<4`): with
  `--no-build-isolation`, pip does not check build requirements.
- **markdown** tests with `library/python-yaml` instead of PyYAML's module
  copied out of its source archive.
- **Git checkouts** come as upstream archives of the same commits: munit for
  `library/libei`, pythoncapi-compat and gobject-introspection-tests for
  `library/python-gobject`.
- **fdk-aac** computes its mono test sample the way `test/run-test.sh`
  does with ffmpeg, and the script checks its MD5.
- **libvpx**'s `sources.sh` downloads the test vectors that
  `test/test-data.mk` lists for the configured tests, checks them against
  `test/test-data.sha1`, and packs them reproducibly (1.7 GB, downloaded
  once into `.cache/distfiles/libvpx-test-data/`).
- **stunnel** does not run `make check` yet: its harness needs Python's
  cryptography, which the tree does not package.

## Building them

Every source downloads from its URL, is checked in next to its recipe, or
is generated by the recipe's `sources.sh` (the Rust tools' crates and
libvpx's test vectors), so the tree builds without canopa-linux:

```sh
tools/build.sh --keep-going
```

This runs the [stages](bootstrap.md#running-the-stages), which build only
the drafts that the LFS tree and CPS need, three times each: in stage 1,
in stage 2, and in the check. `tools/build.sh --stage self` then builds the
other drafts once, from `canopa` alone. `staged-recipes.txt` lists the
recipes the stages start from.

LLVM, Rust, Mesa, and Boost with their full test targets may need more time
than the four hours `tools/bootstrap-worker.kdl` grants; set
`CPS_WORKER_CONFIG`.

## What needs work before or during the first build

The importer marks every command it could not translate with a
`TODO(import)` comment line above it. One recipe still has one:

- `library/wayfire` takes doctest, yyjson, and wlroots from a VM fixture
  and checks its source with a VM-only script. `library/yyjson` and
  `library/wlroots` now have recipes; doctest does not.

The others are curated ("Curated from canopa-linux" in the header):

- VM-only helpers (license-notice installers, pytest observers, evidence
  and test-source guards, build helpers) are replaced by their plain
  commands. Recipes that sourced a helper now pin their source tarball.
- `library/glib` installs the minimal GLib and GObject Introspection of the
  book's bootstrap into a private prefix under `/build`, not the read-only
  root, and packages only the final GLib with introspection. Its
  `NOTES.md` explains the steps.
- Build toolchains do not run triggers, so `apps/xdg-user-dirs`,
  `library/polkit`, and `system/shared-mime-info` point
  `XML_CATALOG_FILES` at the DocBook catalog fragments themselves, and
  `apps/glib-networking` compiles the installed GSettings schemas into a
  private directory for its tests.
- Tests of an installed payload put `$DESTDIR` first on `PYTHONPATH`,
  `PATH`, or `GSETTINGS_SCHEMA_DIR` rather than copying it into the root.
- `chown`, `useradd`, and writes under `/var` are gone: manifests name
  owners, and `sysusers.d` and `tmpfiles.d` create accounts and state.
- The tree has no Xvfb, xts, or piglit, so the suites that need an X server
  skip; `library/libxkbcommon` excludes its X11 suite, which errors instead.
  `library/spirv-llvm-translator` runs no lit suite, as in the book:
  `devel/llvm` does not ship LLVM's private test tools.
- The sandbox's `/sys` is an empty directory, not sysfs, so
  `library/umockdev` drops the two tests that need the real one.
- `apps/wayfire-plugins-extra` builds without canopa-linux's
  `glib-main-loop-borrowed-reference.patch`, which existed only in the VM.

Five packages were still in progress in canopa-linux and have no published
build to take library dependencies from: `library/python-typogrify`,
`devel/gi-docgen`, `library/librsvg`, `library/libvpx`, `devel/glslc`.

canopa-linux built some packages twice to close book cycles. A recipe here
is built once per [stage](bootstrap.md), so the importer broke each cycle
at the dependency that pointed later in canopa-linux's build order. A build
dependency became a bootstrap request, and a run-time one was dropped:

| Recipe | Dependency | Kind |
| --- | --- | --- |
| `library/libva` | `library/mesa` | build, now a bootstrap request (canopa-linux rebuilt libva after Mesa) |
| `system/blfs-shell-config` | `devel/xorg-build-config` | build, now a bootstrap request |
| `library/p11-kit` | `system/make-ca` | run time |
| `library/freetype` | `library/harfbuzz` | run time |
| `apps/cantarell-fonts`, `apps/dejavu-fonts` | `system/font-cache-config` | run time |
| `apps/mkfontscale` | `apps/encodings` | run time |
| `library/libxkbcommon` | `system/xkeyboard-config` | run time |

Images that need the run-time half install the dropped package explicitly.
Stage 1 builds libva without Mesa, and stage 2 builds it with stage 1's
Mesa, as canopa-linux's rebuild did. Linux-PAM also takes an earlier
`library/systemd` through a bootstrap request, because systemd is built
with Linux-PAM ([build cycles](bootstrap.md#build-cycles)).

Packages that link only libsystemd or libudev request `library/systemd`,
the client libraries that the systemd recipe splits out, instead of
`system/systemd`. A package that canopa-linux recorded as needing systemd
itself keeps `system/systemd`.

## Overlap with the LFS recipes

canopa-linux's `system/libseccomp` is this tree's curated
`library/libseccomp`, so it was not imported; BLFS packages that need it
request that recipe. Two commands exist in both an LFS and a BLFS package:
`traceroute` (Inetutils and BLFS Traceroute) and `mkpasswd` (Expect and
Whois). canopa-linux's LFS continuation builds Inetutils without
`traceroute` and Expect without `mkpasswd`, and so does this tree.
