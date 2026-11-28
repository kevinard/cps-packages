#!/usr/bin/env python3
"""Draft recipes from the Canopa BLFS build in canopa-linux.

usage: tools/import-blfs.py [--force] CANOPA_LINUX [NAME...]

canopa-linux builds the BLFS book by hand in a VM and records, for each
package, its build commands (blfs/recipes/system/NAME.sh), its reviewed file
list (blfs/manifests/system/NAME.kdl), its build requirements
(blfs/batches/*.json), its source lock (blfs/sources.json) and the ELF
dependencies of what it published (.work/lfs/repos/canopa). This script
turns that record into recipes/CATEGORY/NAME/ drafts:

  - The package is renamed into this tree's categories. A library that also
    installs programs becomes library/NAME plus a tools package, as the LFS
    import did; CATEGORY below says where each tools package goes.
  - Templates collect the paths of canopa-linux's file list with disjoint
    patterns per package. Setuid files, non-root owners, empty directories,
    triggers, tmpfiles and sysusers declarations become explicit actions.
  - The toolchain is build/blfs plus the recorded build requirements and the
    packages that provided the libraries the published package linked.
    Against canopa-linux's build order, a build requirement that would close
    a cycle becomes a bootstrap request (docs/bootstrap.md) and a run-time
    requirement that would close one is dropped. Both are reported.
  - The script keeps the recorded commands. Staging, logging and
    unprivileged-user wrappers of the VM become plain commands; lines that
    need inputs that existed only in the VM are marked "TODO(import)".
  - Sources are pinned from canopa-linux's source cache; book patches are
    checked in next to the recipe.

Nothing is built. Existing recipe directories are skipped unless --force is
given; never regenerate a recipe that was curated after its import.
Writes docs/blfs-packages.tsv and .cache/import-blfs/report.json.
"""
import collections
import hashlib
import json
import re
import shlex
import sys
import tarfile
import zipfile
from pathlib import Path

TOP = Path(__file__).resolve().parent.parent
ZERO = '0' * 64

# Where a program or data package, or the tools of a library, go. Anything
# not listed is apps/.
CATEGORY = {}
for _cat, _names in {
    'system': '''make-ca ca-certificates openssh btrfs-progs dosfstools gptfdisk cpio linux-pam
        libcap-pam sudo polkit efibootmgr efivar keyutils mdadm jfsutils xfsprogs ntfs-3g fuse3
        iptables iw net-tools wireless-tools lm-sensors smartmontools hdparm sg3-utils sysstat
        pciutils usbutils hwdata login-shells blfs-shell-config lsb-tools cracklib libpwquality
        mitkrb cyrus-sasl openldap traceroute upower gpm font-cache-config p11-kit libnl
        libatasmart libndp stunnel seatd xkeyboard-config iso-codes shared-mime-info''',
    'devel': '''cmake rpcsvc-proto unifdef yasm patchelf nasm dtc intltool git cbindgen
        rust-bindgen cargo-c rust llvm spirv-tools spirv-headers vulkan-headers glslang glslc
        spirv-llvm-translator libclc vala util-macros xorgproto xtrans xcb-proto
        wayland-protocols docbook-xml docbook-xsl glm nlohmann-json fast-float utfcpp
        xorg-build-config book-maintenance-config font-util icon-naming-utils check umockdev
        gi-docgen asciidoc sassc wayland libxslt libxml2 icu slang luajit gpgme libevent
        abseil-cpp double-conversion highway''',
}.items():
    for _name in _names.split():
        CATEGORY[_name] = _cat

# Python distributions whose name here is not python-NAME.
PYTHON_NAMES = {
    'dbus-python': 'python-dbus', 'meson-python': 'python-meson-python', 'pygobject3': 'python-gobject', 'pycairo': 'python-cairo',
    'pyyaml': 'python-yaml', 'pyxdg': 'python-xdg', 'python-build': 'python-build',
}
# Python distributions that are programs, not modules other code imports.
PYTHON_PROGRAMS = {'lsb-tools', 'xcb-proto', 'asciidoc', 'gi-docgen'}
# Libraries that read their configuration from /etc: the library package
# keeps etc/ instead of the tools package.
LIBRARY_ETC = {'fontconfig', 'p11-kit', 'libnl', 'unixodbc', 'linux-pam', 'mitkrb'}
# Paths that belong to the tools package of a split recipe.
TOOL_PATHS = ('usr/bin/', 'usr/libexec/', 'usr/share/man/man1/', 'usr/share/man/man8/',
              'usr/lib/systemd/', 'usr/lib/sysusers.d/', 'usr/lib/tmpfiles.d/',
              'usr/share/bash-completion/', 'usr/share/zsh/', 'usr/share/fish/')
# HTTPS locations for sources whose recorded URL is plain HTTP; the BLFS
# conglomeration mirror serves the same bytes (size and digest are pinned).
URL_FALLBACKS = {
    'paxmirabilis-20240817.tgz': 'https://ftp.osuosl.org/pub/blfs/conglomeration/pax/paxmirabilis-20240817.tgz',
}
# Libraries that this tree splits out of an LFS package, by the canopa-linux
# package that published them. A package that only links them requests the
# library package instead of the whole LFS package.
LINKED_LIBRARIES = {'system/systemd': 'library/systemd'}
# Build requirements that close a cycle with an LFS recipe of this tree,
# which the BLFS order cannot see: systemd is built with Linux-PAM, so
# Linux-PAM takes an earlier build of library/systemd (docs/bootstrap.md).
BOOTSTRAP_REQUESTS = {'system/linux-pam': {'library/systemd'}}
# Accounts canopa-linux gave fixed IDs (their sysusers.d files keep them).
ACCOUNTS = {'0': 'root', '83': 'ldap', '27': 'polkitd'}
# Facets the built-in rules miss.
EXTRA_FACETS = (('usr/lib/*.a', 'devel'), ('usr/share/gtk-doc/**', 'doc'),
                ('usr/share/gir-1.0/**', 'devel'), ('usr/share/vala/vapi/**', 'devel'),
                ('usr/share/vala-*/vapi/**', 'devel'))
# The LFS packages build/blfs provides; recipes do not list them again.
BLFS_BASE = '''devel/gcc devel/binutils devel/linux-headers devel/make devel/pkgconf devel/m4
    devel/bison devel/flex devel/bc devel/gperf devel/perl devel/python library/python
    devel/meson devel/ninja system/filesystem system/glibc system/gcc-libs system/bash
    system/coreutils system/grep system/sed system/gawk system/findutils system/diffutils
    system/tar system/gzip system/bzip2 system/xz system/zstd devel/patch devel/autoconf
    devel/automake devel/libtool library/libltdl devel/gettext library/gettext devel/texinfo
    devel/groff system/file library/libmagic'''.split()
# Commands canopa-linux's VM helpers ran that no CPS build needs.
DROP = [
    r'^#!/usr/bin/env bash$', r'^set -euo pipefail$', r'^umask 0?22$',
    r'^source /canopa/tools/stage\.sh$', r'sha256sum -c -?$', r'^pkg_begin ', r'^pkg_end$',
    r'^cp "\$\{BASH_SOURCE\[0\]\}"', r'^ldconfig$', r'^test ! -e "\$build"$',
    r'/canopa/logs/', r'^\s*chown -R builder:builder ', r'/canopa/inputs/verify-',
    r'original-input-guard', r'/canopa/inputs/(capture|review)-', r'source-byte-guard', r'^\s*test_index=0$',
    r'build-user-identity\.txt', r'unprivileged-build-user\.txt',
    r'^# Sources \(SHA-256\):?$', r'^#\s+[0-9a-f]{64}  ', r'^# Book: ',
]
WRAPPERS = ('run_test', 'run_root_test', 'as_builder', 'run_builder', 'run_build', 'run_private')
NORMALIZE = '''
# Canopa has a merged /usr: sbin directories merge into usr/bin.
for directory in bin sbin usr/sbin; do
    if [ -d "$DESTDIR/$directory" ] && [ ! -L "$DESTDIR/$directory" ]; then
        install -d "$DESTDIR/usr/bin"
        cp -a "$DESTDIR/$directory/." "$DESTDIR/usr/bin/"
        rm -rf "$DESTDIR/$directory"
    fi
done
if [ -d "$DESTDIR/usr/lib64" ] && [ ! -L "$DESTDIR/usr/lib64" ]; then
    install -d "$DESTDIR/usr/lib"
    cp -a "$DESTDIR/usr/lib64/." "$DESTDIR/usr/lib/"
    rm -rf "$DESTDIR/usr/lib64"
fi
'''


def q(value):
    return json.dumps(str(value), ensure_ascii=False)


def sha256(path):
    digest = hashlib.sha256()
    with open(path, 'rb') as stream:
        for block in iter(lambda: stream.read(1 << 20), b''):
            digest.update(block)
    return digest.hexdigest()


def translate(path):
    """canopa-linux paths, in this tree's merged-/usr layout."""
    for old, new in (('usr/sbin/', 'usr/bin/'), ('sbin/', 'usr/bin/'), ('bin/', 'usr/bin/'),
                     ('usr/lib64/', 'usr/lib/')):
        if path.startswith(old):
            return new + path[len(old):]
    return {'usr/sbin': 'usr/bin', 'sbin': 'usr/bin', 'bin': 'usr/bin'}.get(path, path)


class Canopa:
    def __init__(self, root):
        self.root = root
        self.blfs = root / 'blfs'
        rows = [line.split('\t') for line in (self.blfs / '13.1-systemd.tsv').read_text().splitlines()[1:]]
        self.order = [row[1] for row in rows]
        self.versions = {row[1]: row[2] for row in rows}
        self.sections = {row[1]: row[0] for row in rows}
        self.sources = collections.defaultdict(list)
        for entry in json.loads((self.blfs / 'sources.json').read_text()):
            self.sources[entry['filename']].append(entry)
        self.distfiles = [root / '.work/blfs/sources', root / '.work/lfs/sources']
        self.batches = {}
        for path in sorted((self.blfs / 'batches').glob('*.json')):
            for entry in json.loads(path.read_text()).get('packages', []):
                if self.versions.get(entry['package']) == entry['version'] or entry['package'] not in self.batches:
                    self.batches[entry['package']] = dict(entry, batch=path.stem)
        self.published = {}
        repo = root / '.work/lfs/repos/canopa/manifests'
        for path in repo.iterdir():
            text = path.read_text(errors='replace')
            match = re.search(r'^package "([^"]+)" .*?version="([^"]+)"', text, re.M)
            if match:
                self.published.setdefault(match[1], {})[match[2]] = dict(
                    provides=re.findall(r'^\s*provides "([^"]+)"', text, re.M),
                    caps=re.findall(r'^\s*require-capability "([^"]+)"', text, re.M))

    def script(self, name):
        version = self.versions[name]
        short = name.split('/', 1)[1]
        for path in [self.blfs / 'recipes/system' / f'{short}.sh', *sorted((self.blfs / 'recipes/rebuilds').glob(f'{short}-*.sh'))]:
            if path.is_file() and re.search(rf'^# {re.escape(name)} {re.escape(version)}\b', path.read_text(), re.M):
                return path
        return self.blfs / 'recipes/system' / f'{short}.sh'

    def distfile(self, filename):
        for directory in self.distfiles:
            if (directory / filename).is_file():
                return directory / filename
        return None

    def build_entry(self, name):
        return self.published.get(name, {}).get(self.versions[name])


def parse_manifest(text):
    """The entries of a canopa-linux manifest, in translated paths."""
    head = re.search(r'^package "([^"]+)" (.*) \{$', text, re.M)
    attrs = dict(re.findall(r'([a-z-]+)=("(?:[^"\\]|\\.)*"|[^ ]+)', head[2]))
    meta = {key: json.loads(value) if value.startswith('"') else value for key, value in attrs.items()}
    entries, requires, blocks, decls = [], [], [], []
    lines = text.splitlines()
    i = 0
    while i < len(lines):
        line = lines[i].strip()
        i += 1
        match = re.match(r'(file|dir|symlink|hardlink) "([^"]+)"(.*)$', line)
        if match:
            props = dict(re.findall(r'([a-z-]+)=("[^"]*"|#?[A-Za-z0-9_.]+)', match[3]))
            props = {k: v.strip('"') for k, v in props.items()}
            entries.append(dict(kind=match[1], path=translate(match[2]), **props))
            continue
        match = re.match(r'require "([^"]+)"', line)
        if match:
            requires.append(match[1])
            continue
        match = re.match(r'(tmpfiles|sysusers) "([^"]+)"$', line)
        if match:
            decls.append((match[1], match[2]))
            continue
        if line.startswith('trigger '):
            block = [line]
            while not lines[i].strip() == '}':
                block.append(lines[i].strip())
                i += 1
            i += 1
            blocks.append(block)
    return meta, entries, requires, blocks, decls


def naming(short, shape):
    """(primary package, tools package or None) for a canopa-linux name."""
    if short.startswith('perl-'):
        return 'library/' + short, None
    if shape['python'] and not shape['libraries']:
        if short in PYTHON_PROGRAMS:
            return f"{CATEGORY.get(short, 'apps')}/{short}", None
        base = PYTHON_NAMES.get(short, 'python-' + re.sub(r'^python-|-python$', '', short))
        return 'library/' + base, None
    if shape['libraries'] and shape['programs']:
        tools = short + '-tools' if short.startswith('lib') else short
        return 'library/' + short, f"{CATEGORY.get(short, 'apps')}/{tools}"
    if shape['libraries']:
        return 'library/' + short, None
    return f"{CATEGORY.get(short, 'apps')}/{short}", None


def compress(owner, paths):
    """Disjoint collect patterns: {output: [pattern, ...]} for path -> class."""
    tree = {}
    for path in paths:
        node = tree
        for part in path.split('/')[:-1]:
            node = node.setdefault(part + '/', {})
        node.setdefault('', []).append(path)

    def classes(node):
        found = {owner[p] for p in node.get('', [])}
        for key, child in node.items():
            if key:
                found |= classes(child)
        return found

    result = collections.defaultdict(list)

    def walk(node, prefix):
        found = classes(node)
        if len(found) == 1 and prefix:
            result[next(iter(found))].append(prefix + '**')
            return
        direct = node.get('', [])
        direct_classes = {owner[p] for p in direct}
        if len(direct_classes) == 1 and prefix:
            result[next(iter(direct_classes))].append(prefix + '*')
        else:
            for path in sorted(direct):
                result[owner[path]].append(path)
        for key in sorted(k for k in node if k):
            walk(node[key], prefix + key)

    walk(tree, '')
    return result


def glob_match(pattern, path):
    regex = ''
    parts = pattern.split('/')
    for index, part in enumerate(parts):
        if part == '**':
            regex += '(?:[^/]+/)*[^/]+' if index == len(parts) - 1 else '(?:[^/]+/)*'
            continue
        regex += re.escape(part).replace(r'\*', '[^/]*').replace(r'\?', '[^/]')
        if index < len(parts) - 1:
            regex += '/'
    return re.fullmatch(regex, path) is not None


def convert_script(text, name, source_files, renames, report):
    """The recorded build commands as a CPS recipe script."""
    short = name.split('/', 1)[1]
    lines = text.splitlines()
    out = []
    used = set()
    notes = []
    i = 0
    heredoc = None
    while i < len(lines):
        # Inside a heredoc, lines are data: only rename paths.
        if heredoc:
            line = lines[i]
            i += 1
            if heredoc[1]:
                line = substitute(line)
            for old, new in renames.items():
                line = line.replace(old, new)
            out.append(line)
            if line.strip() == heredoc[0] or (heredoc[2] and line.lstrip('\t') == heredoc[0]):
                heredoc = None
            continue
        match = re.match(r'^(\w+)\(\) *\{$', lines[i])
        if match and match[1] in WRAPPERS:
            # A wrapper's body ends at the first closing brace in column 0.
            used.add(match[1])
            i += 1
            while i < len(lines) and lines[i].rstrip() != '}':
                i += 1
            i += 1
            continue
        # One logical command: physical lines joined by trailing backslashes.
        physical = [lines[i]]
        i += 1
        while i < len(lines) and (physical[-1].endswith('\\') or open_quote('\n'.join(physical))):
            physical.append(lines[i])
            i += 1
        logical = ' '.join(l.rstrip('\\').strip() for l in physical)
        start = re.search(r"<<(-?)\s*(['\"]?)([A-Za-z_][A-Za-z0-9_]*)\2", logical)
        start = start if start and not logical.startswith('#') else None

        def drop():
            # A dropped command takes its heredoc body with it.
            nonlocal i
            if start:
                while i < len(lines) and lines[i].strip() != start[3]:
                    i += 1
                i += 1

        if any(re.search(pattern, logical) for pattern in DROP if pattern != r'sha256sum -c -?$'):
            drop()
            continue
        if re.search(r'sha256sum -c', logical):
            named = re.findall(r'[0-9a-f]{64}  ([^\s\'"]+)', logical)
            if named and all('/' not in f or f.startswith('/sources/') for f in named):
                drop()
                continue
        if 'preserve-xorg-package-generated-font-indexes.py' in logical:
            out.append("# The xorg-font-indexes trigger of apps/mkfontscale generates the font")
            out.append("# indexes, so the package does not ship the ones its install made.")
            out.append('find "$DESTDIR/usr/share/fonts" \\( -name fonts.dir -o -name fonts.scale -o -name encodings.dir \\) -delete')
            continue
        note = re.match(r"""^printf '%s\\n' (['"])(.*)\1 > "\$\{PKG%/proto\}/test-note\.txt"$""", logical)
        if note:
            notes.append(note[2])
            out.append('# Test note from canopa-linux: ' + note[2])
            continue
        if not out and re.match(r'# (system|bootstrap)/', logical):
            continue
        converted = []
        for line in physical:
            line = substitute(line)
            for old, new in renames.items():
                line = line.replace(old, new)
            converted.append(line)
        if len(converted) == 1 and not converted[0].strip() and out and not out[-1].strip():
            continue
        joined = '\n'.join(converted)
        foreign = [t for t in re.findall(r'(?<![\w$}./-])/build/([A-Za-z0-9_.+-]+)', joined)
                   if not (t == short or t.startswith(short + '-') or t.startswith('blfs-') or t in ('evidence', 'home'))]
        if (re.search(r'/canopa/', joined) or foreign) and not logical.startswith('#'):
            report['todo'].setdefault(name, []).append(logical)
            out.append('# TODO(import): needs an input that existed only in the canopa-linux VM')
        elif writes_host(logical):
            report['todo'].setdefault(name, []).append(logical)
            out.append('# TODO(import): writes into the build root, which is read-only in CPS;')
            out.append('# provide this file from a package in the toolchain or point the build at it.')
        elif re.search(r'(^|[;&|(]\s*)(mount|umount|unshare|setcap|sysctl)\s|/proc/sys/', joined) and not logical.startswith('#'):
            report['todo'].setdefault(name, []).append(logical)
            out.append('# TODO(import): needs privileges that the CPS build sandbox does not grant.')
        elif re.search(r'(^|[;&|(]\s*)(useradd|groupadd|usermod|groupmod|chown|chgrp)\s', joined) and not logical.startswith('#'):
            report['todo'].setdefault(name, []).append(logical)
            out.append('# TODO(import): changes accounts or ownership on the build host; CPS builds')
            out.append('# run unprivileged, and manifests name owners (docs/accounts.md).')
        elif re.search(r'cp -a "\$DESTDIR"?/?\.? /$|cp -a "\$DESTDIR/\." /$', joined.strip()):
            report['todo'].setdefault(name, []).append(logical)
            out.append('# TODO(import): installs into the build root, which is read-only in CPS;')
            out.append('# build the bootstrap half as its own recipe or point the build at $DESTDIR.')
        out.extend(converted)
        if start:
            heredoc = (start[3], not start[2], bool(start[1]))
    body = '\n'.join(out).strip('\n')
    if re.search(r'\bXvfb\b|xvfb-run', body):
        report['todo'].setdefault(name, []).append('tests start a private Xvfb display server')
    shims = ''
    if used:
        shims = ('# canopa-linux ran these steps as an unprivileged "builder" user and kept\n'
                 '# their logs; CPS builds run unprivileged and keep the build log.\n')
        shims += ''.join(f'{fn}() {{ "$@"; }}\n' for fn in sorted(used))
    prelude = 'set -o pipefail\n'
    if '/build/evidence' in body:
        prelude += 'mkdir -p /build/evidence\n'
    body = prelude + shims + body + '\n' + NORMALIZE
    return body, notes


def open_quote(text):
    """Whether a shell command continues on the next line inside quotes."""
    if text.lstrip().startswith('#') or '<<' in text:
        return False
    try:
        shlex.split(text, comments=True)
    except ValueError as error:
        return 'quotation' in str(error)
    return False


def writes_host(command):
    """Whether a shell command writes below /etc, /usr or /var of the build root."""
    if command.startswith('#'):
        return False
    words = command.replace(';', ' ; ').split()
    for index, word in enumerate(words):
        target = word.strip('\'"')
        if not re.match(r'/(etc|usr|var)(/|$)', target):
            continue
        before = words[index - 1] if index else ''
        verbs = {w for w in words[:index] if w in ('install', 'mkdir', 'cp', 'ln', 'mv', 'touch', 'tee', 'rm')}
        last = index == len(words) - 1 or words[index + 1] in (';', '&&', '||', '|')
        if before in ('>', '>>') or word.startswith(('>/', '>>/')):
            return True
        if verbs - {'ln'} or ('ln' in verbs and last):
            return True
    return False


def substitute(line):
    """canopa-linux's VM staging variables and paths, in CPS terms."""
    line = line.replace('${PKG%/proto}', '/build/evidence')
    line = re.sub(r'\$\{PKG\}', '${DESTDIR}', line)
    line = re.sub(r'\$PKG\b', '$DESTDIR', line)
    line = line.replace('/sources/blfs-build/', '/build/')
    # A private Xvfb canopa-linux put first in PATH for display tests.
    line = line.replace('/canopa/bootstrap/xorg-test-server/bin:', '')
    # Test inputs canopa-linux unpacked next to its sources; /sources is read-only.
    line = re.sub(r'/sources/blfs-(testdeps|support|private)/', r'/build/blfs-\1/', line)
    line = re.sub(r"su builder -s /bin/bash -c ", 'bash -c ', line)
    line = line.replace('test "$(id -u)" -ne 0 && test "$(id -un)" = builder && ', '')
    line = line.replace('test "$(id -u)" -ne 0 && ', '')
    line = re.sub(r'\bexport MAKEFLAGS=-j\d+ ?', 'export ', line)
    line = re.sub(r'^export $', '', line)
    if re.search(r'\bninja\b', line):
        line = re.sub(r'(?<=\s)-j\s?\d+\b', '-j "$CPS_BUILD_JOBS"', line)
    elif re.search(r'\bmake\b', line):
        line = re.sub(r'\s-j\s?\d+\b', '', line)
    if '--fuzz' not in line:
        line = re.sub(r'(\bpatch\b(?: -d \S+)?) -Np(\d)\b', r'\1 --batch --forward --fuzz=0 -p\2', line)
    return line


def main(argv):
    force = '--force' in argv
    args = [a for a in argv if a != '--force']
    if not args:
        sys.exit(__doc__)
    canopa = Canopa(Path(args[0]).resolve())
    selected = set(args[1:])
    report = dict(todo={}, cycles=[], unmapped={}, missing_sources={}, unpublished=[], skipped=[],
                  no_url={}, overlaps=[], unused_patches={})

    # This tree's names for the LFS packages canopa-linux built on.
    lfs_map = {}
    for row in (TOP / 'docs/lfs-packages.tsv').read_text().splitlines()[1:]:
        cols = row.split('\t')
        lfs_map[cols[1]] = cols[4].split(',')
    lfs_map['system/linux-api-headers'] = ['devel/linux-headers']
    existing = set()
    for path in (TOP / 'recipes').glob('*/*/*.kdl'):
        match = re.search(r'^package "([^"]+)"', path.read_text(), re.M)
        if match:
            existing.add(match[1])

    # First pass: names, shapes, outputs.
    info = {}
    soname = {}
    for name in canopa.order:
        short = name.split('/', 1)[1]
        text = (canopa.blfs / 'manifests/system' / f'{short}.kdl').read_text()
        meta, entries, requires, triggers, decls = parse_manifest(text)
        published = canopa.build_entry(name)
        if not published:
            report['unpublished'].append(name)
        files = [e for e in entries if e['kind'] != 'dir']
        libraries = [p for p in (published or {}).get('provides', []) if p.startswith('cap/elf/')]
        if not published:
            libraries = [e['path'] for e in files if re.fullmatch(r'usr/lib/lib[^/]+\.so\.[0-9.]+', e['path'])]
        shape = dict(
            libraries=bool(libraries),
            programs=any(e['path'].startswith('usr/bin/') and not e['path'].endswith('-config') for e in files),
            python=any('/site-packages/' in e['path'] for e in files))
        primary, tools = naming(short, shape)
        for cap in (published or {}).get('provides', []):
            soname[cap] = name
        info[name] = dict(short=short, meta=meta, entries=entries, requires=requires, triggers=triggers,
                          decls=decls, published=published, primary=primary, tools=tools,
                          outputs=[primary] + ([tools] if tools else []))
        curated = TOP / 'recipes' / primary / 'build.kdl'
        if curated.is_file() and '// Imported from canopa-linux' not in curated.read_text():
            # This tree already curates the package; depend on what it builds.
            report['overlaps'].append([name, primary])
            info[name]['outputs'] = [re.search(r'^package "([^"]+)"', m.read_text(), re.M)[1]
                                     for m in curated.parent.glob('*.kdl') if m.name != 'build.kdl']

    outputs_of = {name: data['outputs'] for name, data in info.items()}
    outputs_of.update(lfs_map)
    outputs_of.update({library: [library] for library in LINKED_LIBRARIES.values()})
    for name, versions in canopa.published.items():
        if name in info or name in lfs_map:
            continue
        # LFS packages published under a name the LFS inventory does not list.
    for name, versions in canopa.published.items():
        if name in lfs_map:
            for rec in versions.values():
                for cap in rec['provides']:
                    soname.setdefault(cap, name)

    # Build requirements: recorded ones, ELF ones, and the Xorg environment.
    deps = {}
    for name, data in info.items():
        recorded = set(canopa.batches.get(name, {}).get('build_requires') or [])
        wanted = set(recorded)
        data['linked'] = set()
        for cap in (data['published'] or {}).get('caps', []):
            base = '/'.join(cap.split('/')[:4])
            provider = soname.get(base)
            if provider:
                data['linked'].add(provider)
                if provider in LINKED_LIBRARIES and provider not in recorded:
                    provider = LINKED_LIBRARIES[provider]
                wanted.add(provider)
        script = canopa.script(name).read_text()
        if '/etc/profile.d/xorg.sh' in script:
            wanted.add('system/xorg-build-config')
        wanted.discard(name)
        deps[name] = wanted

    # Break cycles among BLFS packages against canopa-linux's build order. A
    # recipe follows what its toolchain needs, including what those packages
    # require at run time, so both kinds of edges count.
    position = {name: i for i, name in enumerate(canopa.order)}
    bootstrap = {}
    for name, earlier in BOOTSTRAP_REQUESTS.items():
        deps[name] -= earlier
        bootstrap.setdefault(name, set()).update(earlier)
    runtime = {n: {r for r in data['requires'] if r in info and r != n and r not in data['linked']}
               for n, data in info.items()}
    while True:
        graph = {n: {d for d in deps[n] | runtime[n] if d in info} for n in info}
        index, low, stack, on, sccs, counter = {}, {}, [], set(), [], [0]

        def strong(v):
            index[v] = low[v] = counter[0]
            counter[0] += 1
            stack.append(v)
            on.add(v)
            for w in graph[v]:
                if w not in index:
                    strong(w)
                    low[v] = min(low[v], low[w])
                elif w in on:
                    low[v] = min(low[v], index[w])
            if low[v] == index[v]:
                comp = []
                while True:
                    w = stack.pop()
                    on.discard(w)
                    comp.append(w)
                    if w == v:
                        break
                if len(comp) > 1:
                    sccs.append(comp)

        sys.setrecursionlimit(10000)
        for v in graph:
            if v not in index:
                strong(v)
        if not sccs:
            break
        for comp in sccs:
            members = set(comp)
            for v in comp:
                for w in list(graph[v] & members):
                    if position[w] > position[v]:
                        if w in deps[v]:
                            deps[v].discard(w)
                            bootstrap.setdefault(v, set()).add(w)
                            report['cycles'].append([v, w, 'build'])
                        if w in runtime[v]:
                            runtime[v].discard(w)
                            info[v]['requires'] = [r for r in info[v]['requires'] if r != w]
                            report['cycles'].append([v, w, 'runtime'])

    blfs_base = set(BLFS_BASE)
    rows = []
    for name in canopa.order:
        data = info[name]
        if selected and data['short'] not in selected and name not in selected:
            continue
        recipe_dir = TOP / 'recipes' / data['primary']
        recipe = recipe_dir / 'build.kdl'
        imported = recipe.is_file() and '// Imported from canopa-linux' in recipe.read_text()
        if recipe_dir.exists() and not (force and imported):
            # Never replace a recipe this tree curates, even with --force.
            report['skipped'].append(name)
            rows.append('\t'.join([canopa.sections[name], name, canopa.versions[name], data['primary'],
                                   data['primary'], 'existing recipe', canopa.batches.get(name, {}).get('batch', 'first-batch')]))
            continue
        write_recipe(canopa, name, data, deps[name], bootstrap.get(name, set()), outputs_of, blfs_base,
                     report)
        rows.append('\t'.join([canopa.sections[name], name, canopa.versions[name], data['primary'],
                               ','.join(data['outputs']), upstream(canopa.versions[name]) + '-1',
                               canopa.batches.get(name, {}).get('batch', 'first-batch')]))
    if not selected:
        header = 'blfs_chapter\tcanopa_package\tcanopa_version\tcps_recipe\tcps_packages\tcps_version\tcanopa_batch\n'
        (TOP / 'docs/blfs-packages.tsv').write_text(header + '\n'.join(rows) + '\n')
    out = TOP / '.cache/import-blfs'
    out.mkdir(parents=True, exist_ok=True)
    (out / 'report.json').write_text(json.dumps(report, indent=1, sort_keys=True) + '\n')
    print(f'wrote {len(rows) - len(report["skipped"])} recipes, kept {len(report["skipped"])} curated ones; '
          f'report in {out / "report.json"}')


def upstream(version):
    return version.rsplit('-', 1)[0]


def epoch_of(path):
    try:
        if path.name.endswith('.zip'):
            with zipfile.ZipFile(path) as archive:
                import datetime
                newest = max(info.date_time for info in archive.infolist())
                return int(datetime.datetime(*newest, tzinfo=datetime.timezone.utc).timestamp())
        with tarfile.open(path) as archive:
            newest = 0
            for count, member in enumerate(archive):
                newest = max(newest, int(member.mtime))
                if count > 2000:
                    break
            return newest or None
    except (tarfile.TarError, OSError, zipfile.BadZipFile, EOFError):
        return None


def write_recipe(canopa, name, data, deps, bootstrap, outputs_of, blfs_base, report):
    short, meta = data['short'], data['meta']
    recipe_dir = TOP / 'recipes' / data['primary']
    recipe_dir.mkdir(parents=True, exist_ok=True)
    script_path = canopa.script(name)
    script = script_path.read_text()

    # Sources: the files the recorded commands verified or staged, in order.
    variables = {}
    for var, value in re.findall(r'^(\w+)=([^\s;]+)$', script.split('\npkg_begin', 1)[0], re.M):
        value = value.strip('\'"')
        variables[var] = re.sub(r'\$\{?(\w+)\}?', lambda m: variables.get(m[1], m[0]), value)

    def expand(word):
        return re.sub(r'\$\{?(\w+)\}?', lambda m: variables.get(m[1], m[0]), word.strip('\'"'))

    pairs = []
    for sha, filename in re.findall(r'([0-9a-f]{64})  ([^\s\'"]+)', script):
        filename = expand(filename)
        if '/' in filename and not filename.startswith('/sources/'):
            continue  # a check of a file inside the build tree
        filename = filename.split('/')[-1]
        if filename not in [p[1] for p in pairs]:
            pairs.append((sha, filename))
    begin = re.search(r'^pkg_begin \S+ (.*)$', script.replace('\\\n', ' '), re.M)
    staged = [expand(w) for w in begin[1].split()] if begin else []
    for filename in staged:
        if filename not in [p[1] for p in pairs]:
            pairs.append((None, filename))
    primary_source = staged[0] if staged else (pairs[0][1] if pairs else None)
    sources, renames = [], {}
    patch_index = 0
    for sha, filename in pairs:
        local = canopa.distfile(filename)
        if '$' in filename or not local:
            report['missing_sources'].setdefault(name, []).append(filename)
            continue
        actual = sha256(local)
        if sha and actual != sha:
            report['missing_sources'].setdefault(name, []).append(filename + ' (digest differs)')
            continue
        urls = []
        for entry in canopa.sources.get(filename, []):
            for key in ('url', 'book_url_source', 'download_url', 'verified_https_mirror', 'canonical_updated_url'):
                if str(entry.get(key, '')).startswith('https://'):
                    urls.append(entry[key])
        if filename in URL_FALLBACKS:
            urls.append(URL_FALLBACKS[filename])
        urls = list(dict.fromkeys(urls))
        if filename.endswith(('.patch', '.diff')):
            applied = [l for l in script.replace('\\\n', ' ').splitlines()
                       if filename in l and not re.search(r'sha256sum|^pkg_begin ', l)]
            if not applied:
                # Recorded and verified, but superseded: the script never uses it.
                report['unused_patches'].setdefault(name, []).append(filename)
                continue
            patch_index += 1
            slug = re.sub(r'[^a-z0-9]+', '-', filename.rsplit('.', 1)[0].lower()).strip('-')
            new = f'{patch_index:04d}-{slug}.patch'
            origin = urls[0] if urls else 'canopa-linux, recorded with its build of ' + name
            header = (f'Origin: {origin}\n'
                      'Upstream status: see the original patch header below.\n'
                      'Purpose: BLFS 13.1-systemd package integration, as canopa-linux applied it.\n\n')
            (recipe_dir / new).write_bytes(header.encode() + local.read_bytes())
            renames[filename] = new
            sources.append(dict(file=new, size=(recipe_dir / new).stat().st_size, sha=sha256(recipe_dir / new), urls=[]))
            continue
        if not urls and local.stat().st_size <= 65536 and not re.search(r'\.(tar|tgz|zip)', filename):
            # A small file canopa-linux generated, such as extracted license notices.
            (recipe_dir / filename).write_bytes(local.read_bytes())
            sources.append(dict(file=filename, size=local.stat().st_size, sha=actual, urls=[]))
            continue
        if not urls:
            report['no_url'].setdefault(name, []).append(filename)
        sources.append(dict(file=filename, size=local.stat().st_size, sha=actual, urls=urls))
    if renames:
        (recipe_dir / '.gitattributes').write_text('*.patch -text -whitespace\n')

    body, notes = convert_script(script, name, sources, renames, report)

    # Packages: assign every path, then derive disjoint patterns.
    entries = data['entries']
    split = data['tools'] is not None
    lib, tools = data['primary'], data['tools']

    def output_of(path):
        if not split:
            return lib
        if path.startswith('etc/'):
            return lib if short in LIBRARY_ETC else tools
        return tools if path.startswith(TOOL_PATHS) else lib

    files = [e for e in entries if e['kind'] != 'dir']
    owner = {}
    for e in files:
        owner[e['path']] = (output_of(e['path']), e.get('preserve') == '#true')
    patterns = compress(owner, list(owner))
    actions = collections.defaultdict(list)
    for e in files:
        mode = e.get('mode', '')
        out = output_of(e['path'])
        special = mode and int(mode, 8) & 0o7000
        names = {k: ACCOUNTS.get(e.get(k[0] + 'id', '0'), e.get(k[0] + 'id')) for k in ('uid', 'gid')}
        if e['kind'] == 'file' and (special or names['uid'] != 'root' or names['gid'] != 'root'):
            line = f'file {q(e["path"])} mode={q(mode)}'
            if names['uid'] != 'root':
                line += f' owner={q(names["uid"])}'
            if names['gid'] != 'root':
                line += f' group={q(names["gid"])}'
            if e.get('preserve') == '#true':
                line += ' preserve=#true'
            actions[out].append(line)
    file_paths = [e['path'] for e in files]
    for e in entries:
        if e['kind'] != 'dir':
            continue
        path = e['path']
        names = {k: ACCOUNTS.get(e.get(k, '0'), e.get(k)) for k in ('uid', 'gid')}
        unusual = e.get('mode', '0755') != '0755' or names['uid'] != 'root' or names['gid'] != 'root'
        empty = not any(p.startswith(path + '/') for p in file_paths)
        if not (unusual or empty) or path in ('etc', 'usr', 'opt', 'usr/bin'):
            continue
        line = f'dir {q(path)} mode={q(e.get("mode", "0755"))}'
        if names['uid'] != 'root':
            line += f' owner={q(names["uid"])}'
        if names['gid'] != 'root':
            line += f' group={q(names["gid"])}'
        actions[output_of(path + '/')].append(line)
    for block in data['triggers']:
        handler = translate(re.search(r'run "([^"]+)"', '\n'.join(block))[1])
        out = output_of(handler) if handler in owner else lib
        actions[out].append(f'file {q(handler)} mode="0755"')
        for output in re.findall(r'^output "([^"]+)"', '\n'.join(block), re.M):
            parent = translate(output).rsplit('/', 1)[0]
            actions[out].append(f'dir {q(parent)} mode="0755"')
        text = '\n'.join('    ' * (0 if j == 0 else 1) + translate_line(l) for j, l in enumerate(block)) + '\n}'
        actions[out].append(text)
    for kind, conf in data['decls']:
        directory = 'usr/lib/sysusers.d/' if kind == 'sysusers' else 'usr/lib/tmpfiles.d/'
        actions[output_of(directory + conf)].append(f'{kind} {q(conf)}')

    # Runtime requirements canopa-linux declared, in this tree's names.
    requires = collections.defaultdict(list)
    for dep in data['requires']:
        if dep in data['linked'] and dep != 'system/glibc':
            continue  # a shared library: publication generates the dependency
        mapped = [o for o in outputs_of.get(dep, []) if o not in data['outputs']]
        if dep in LINKED_LIBRARIES:
            # A declared requirement means the package itself; the library
            # comes with it, and linking it generates its own dependency.
            mapped = [o for o in mapped if o != LINKED_LIBRARIES[dep]]
        if dep not in outputs_of:
            report['unmapped'].setdefault(name, []).append(dep)
        for output in data['outputs']:
            if split:
                # A library keeps what it links or includes; the tools keep
                # the programs and interpreters their scripts run.
                mine = [o for o in mapped if o.startswith('library/') == (output == lib)]
                requires[output] += mine
            else:
                requires[output] += mapped
    if data['published'] and any('libc.so.6' in c for c in data['published']['caps']):
        programs = [p for p in owner if p.startswith(('usr/bin/', 'usr/libexec/'))]
        if programs:
            requires[output_of(programs[0])].insert(0, 'system/glibc')
    if split:
        requires[tools].append(f'{lib}" version="={{version}}')

    manifest_names = []
    for output in data['outputs']:
        filename = 'package.kdl' if output == data['primary'] else output.replace('/', '-') + '.kdl'
        summary = meta.get('summary') or f'{short} from BLFS 13.1-systemd'
        if split:
            summary = summary + (' (library)' if output == lib else ' (tools)')
        text = ('schema-version 1 kind="package-manifest"\n'
                f'package {q(output)} publisher="canopa" summary={q(summary)} '
                f'license={q(meta.get("license", "NOASSERTION"))} homepage={q(meta.get("homepage", "https://www.linuxfromscratch.org/blfs/"))} {{\n')
        for dep in dict.fromkeys(requires[output]):
            text += f'    require "{dep}"\n' if dep.endswith('={version}') else f'    require {q(dep)}\n'
        for action in dict.fromkeys(actions[output]):
            text += ''.join('    ' + l + '\n' for l in action.splitlines())
        mine = [p for p in owner if owner[p][0] == output]
        faceted = set()
        for pattern, facet in EXTRA_FACETS:
            if any(glob_match(pattern, p) for p in mine):
                text += f'    collect {q(pattern)} facet={q(facet)}\n'
                faceted.add(pattern)
        for cls in sorted(patterns, key=lambda c: c[1]):
            if cls[0] != output:
                continue
            for pattern in patterns[cls]:
                covered = [p for p in mine if glob_match(pattern, p)]
                if pattern in faceted or all(any(glob_match(f, p) for f in faceted) for p in covered):
                    continue
                text += f'    collect {q(pattern)}' + (' preserve=#true' if cls[1] else '') + '\n'
        text += '}\n'
        (recipe_dir / filename).write_text(text)
        manifest_names.append(filename)

    # Toolchain: build/blfs, then this tree's names for each requirement.
    toolchain = ['build/blfs']
    for dep in sorted(deps, key=lambda d: (d not in outputs_of, d)):
        mapped = outputs_of.get(dep)
        if not mapped:
            report['unmapped'].setdefault(name, []).append(dep)
            continue
        toolchain += [o for o in mapped if o not in blfs_base]
    toolchain = list(dict.fromkeys(toolchain))
    # A requirement that closes a cycle takes an earlier build instead.
    earlier = [o for dep in sorted(bootstrap) for o in outputs_of.get(dep, [])
               if o not in blfs_base and o not in toolchain]
    earlier = list(dict.fromkeys(earlier))

    local = canopa.distfile(primary_source) if primary_source else None
    epoch = (epoch_of(local) if local else None) or 1785542400
    version = upstream(canopa.versions[name])
    batch = canopa.batches.get(name, {})
    header = [f'// Imported from canopa-linux {name} {canopa.versions[name]} (BLFS 13.1-systemd,',
              f'// batch {batch.get("batch", "first-batch")}). Not built in this tree yet: the script keeps',
              '// the recorded commands; see docs/blfs-migration.md.']
    if batch.get('book'):
        header.append(f'// Book: {batch["book"]}')
    recipe = 'schema-version 1 kind="build-recipe"\n' + '\n'.join(header) + '\n'
    recipe += f'build architecture="x86_64" epoch={epoch} {{\n    toolchain solver="sat-v2" {{\n'
    recipe += f'        publisher "canopa" catalog-sha256="{ZERO}" key-sha256="{ZERO}"\n'
    recipe += ''.join(f'        package {q(p)}\n' for p in toolchain)
    recipe += ''.join(f'        package {q(p)} bootstrap=#true\n' for p in earlier)
    recipe += f'    }}\n    version {q(version + "-1")} upstream-version={q(version)}\n'
    for filename in manifest_names:
        recipe += f'    manifest {q(filename)} sha256={q(sha256(recipe_dir / filename))}\n'
    for s in sources:
        recipe += f'    source {q(s["file"])} size={s["size"]} sha256={q(s["sha"])}'
        if s['urls']:
            recipe += ' {\n' + ''.join(f'        url {q(u)}\n' for u in s['urls']) + '    }\n'
        else:
            recipe += '\n'
    escaped = body.replace('\\', '\\\\')
    if '"""' in escaped:
        escaped = escaped.replace('"""', '"\\"\\"')
    recipe += '    script """\n' + ''.join(('    ' + l).rstrip() + '\n' for l in escaped.splitlines()) + '    """\n}\n'
    (recipe_dir / 'build.kdl').write_text(recipe)


def translate_line(line):
    return re.sub(r'"((?:usr/)?s?bin/[^"]*)"', lambda m: q(translate(m[1])), line)


if __name__ == '__main__':
    main(sys.argv[1:])
