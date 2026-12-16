#!/usr/bin/env python3
"""Helpers for the stages of tools/build.sh; see docs/bootstrap.md.

usage: tools/stage.py plan ORDER_JSON WORK [--all] [CATEGORY/NAME...]
       tools/stage.py attestation BUNDLE PUBLISHER [--complete]
       tools/stage.py compare BUNDLE STAGE2_BUNDLE
       tools/stage.py published BUNDLES
       tools/stage.py stale BUNDLE BUNDLES
       tools/stage.py bump RECIPE
       tools/stage.py newest-first RECIPE REPO...

plan: print the recipes of `cps recipe order --json` output that a stage
builds, in build order: the targets and everything they need, that is the
recipes they follow and the producers of their bootstrap requests. The
targets are the named recipes; without names, the recipes listed in
staged-recipes.txt; with --all, every recipe.

attestation: every ordinary (ordered) toolchain request of the bundle's
recipe must resolve from PUBLISHER, the stage's own publisher. With
--complete, no bootstrap request may be absent. A producer that failed
under --keep-going thus cannot hand its dependents a previous stage's
package, and stage 2 cannot publish a package built without one of its
bootstrap requests.

compare: the two bundles must have the same expanded manifests and payload
files, compared by SHA-256. Prints the files that differ.

published: write BUNDLES/../published.tsv, every package version in the
stage's repository, BUNDLES/../repo.

stale: a published bundle is stale when one of its bootstrap requests was
absent and BUNDLES now publish the package, as a draft built before the
package it optionally uses. A new version of a toolchain package does not
make it stale: the package was built correctly from what it had, and the
check finds the packages whose content does depend on it. Prints the
reasons.

bump: increase the revision of RECIPE's version by one. On a release
branch, whose TRACK file names the track, the first bump adds .TRACK.1 to
the revision and later ones increase that last number, so the track's
versions never take an ID that rolling may publish (docs/tracks.md).

newest-first: before a track publishes RECIPE, every REPO that publishes
one of its packages, rolling's and each newer track's, must publish it at a
higher version. Prints the packages that are not superseded.
"""
import base64
import hashlib
import json
import re
import sys
from pathlib import Path

TOP = Path(__file__).resolve().parent.parent
STAGED = TOP / 'staged-recipes.txt'


def statement(bundle):
    envelope = json.loads((bundle / 'attestation.json').read_text())
    return json.loads(base64.b64decode(envelope['payload']))


def requests(recipe):
    text = recipe.read_text()
    block = re.search(r'^    toolchain solver="sat-v2" \{\n(.*?)^    \}\n', text, re.M | re.S)
    if not block:
        sys.exit(f'{recipe}: no toolchain block')
    for line in block.group(1).splitlines():
        match = re.match(r'\s*package "([^"]+)"(.*)$', line)
        if match:
            # The package name of a selector such as cps://PUBLISHER/NAME@VERSION.
            name = re.sub(r'^cps://[^/]+/', '', match.group(1)).split('@', 1)[0]
            yield name, 'bootstrap=#true' in match.group(2)


def plan(order_json, work, everything, targets):
    order = json.loads(Path(order_json).read_text())
    work = Path(work)

    def recipe_dir(entry):
        return str(Path(entry['recipe']).resolve().parent.relative_to(work.resolve()))

    by_dir = {recipe_dir(entry): entry for entry in order}
    producer = {package: recipe_dir(entry) for entry in order for package in entry['packages']}
    if not targets:
        targets = list(by_dir) if everything else [
            line for line in STAGED.read_text().splitlines()
            if line and not line.startswith('#')]
    for target in targets:
        if target not in by_dir:
            sys.exit(f'no recipe {target}')
    wanted, pending = set(), list(targets)
    while pending:
        current = pending.pop()
        if current in wanted:
            continue
        wanted.add(current)
        entry = by_dir[current]
        pending.extend(recipe_dir(after) for after in entry['after'])
        if not entry['recipe'].endswith('.in'):
            pending.extend(producer[name] for name, bootstrap in requests(Path(entry['recipe']))
                           if bootstrap and name in producer)
    for entry in order:
        if recipe_dir(entry) in wanted:
            print(entry['recipe'])
    return []


def attestation(bundle, publisher, complete):
    toolchain = statement(bundle)['predicate']['toolchain']
    resolved = toolchain['package_manifests']
    absent = toolchain.get('absent_bootstrap_packages', [])
    problems = []
    for name, bootstrap in requests(bundle / 'build.kdl'):
        if bootstrap:
            if complete and name in absent:
                problems.append(f'bootstrap request {name} was absent; '
                                'the previous stage did not publish it')
            continue
        got = resolved.get(name, {}).get('publisher')
        if got != publisher:
            problems.append(f'{name} resolved from {got}, not {publisher}; '
                            'its recipe has not been built in this stage')
    return problems


def subjects(bundle):
    """The SHA-256 of every expanded manifest and payload file of BUNDLE.

    The check builds without an attestation, so both sides are hashed from
    their files rather than read from a signed statement.
    """
    files = [path for path in (bundle / 'manifests').rglob('*.kdl')]
    files += [path for path in (bundle / 'proto').rglob('*') if path.is_file() and not path.is_symlink()]
    return {str(path.relative_to(bundle)): hashlib.sha256(path.read_bytes()).hexdigest() for path in files}


def compare(bundle, other):
    if not (other / 'attestation.json').is_file():
        return [f'{other} has no stage 2 build']
    mine, theirs = subjects(bundle), subjects(other)
    problems = []
    for name in sorted(mine.keys() | theirs.keys()):
        if name not in theirs:
            problems.append(f'{name} only in the check build')
        elif name not in mine:
            problems.append(f'{name} only in the stage 2 build')
        elif mine[name] != theirs[name]:
            problems.append(f'{name} differs')
    return problems


def repo_packages(repo):
    # The package versions a repository has published: every manifest it
    # holds, also those of versions a later one replaced.
    for manifest in (repo / 'manifests').iterdir():
        with manifest.open() as f:
            f.readline()
            match = re.match(r'package "([^"]+)" .*? version="([^"]+)"', f.readline())
        if match:
            yield match.group(1), match.group(2)


def published(bundles):
    # Read the repository, not the bundles: it is what is published, also
    # for versions whose bundle a later build replaced.
    stage = Path(bundles).parent
    rows = {f'{name}\t{version}\n' for name, version in repo_packages(stage / 'repo')}
    (stage / 'published.tsv').write_text(''.join(sorted(rows)))
    return []


def stale(bundle, bundles):
    table = Path(bundles).parent / 'published.tsv'
    versions = dict(line.split('\t') for line in table.read_text().splitlines()) if table.exists() else {}
    toolchain = statement(bundle)['predicate']['toolchain']
    for name in toolchain.get('absent_bootstrap_packages', []):
        if name in versions:
            print(f'built without {name}, now {versions[name]}')
    return []


def track():
    # The release track of this tree, or None on main; see tools/lib.sh.
    path = TOP / 'TRACK'
    return path.read_text().strip() if path.exists() else None


def bump(recipe):
    path = Path(recipe)
    text = path.read_text()
    match = re.search(r'^    version "([^"]+)-(\d+(?:\.\d+)*)"', text, re.M)
    if not match:
        return [f'{recipe}: no version node with a revision']
    upstream, revision = match.groups()
    name = track()
    own = re.fullmatch(rf'(\d+)\.{name}\.(\d+)', revision) if name else None
    if own:
        revision = f'{own[1]}.{name}.{int(own[2]) + 1}'
    elif '.' in revision:
        where = f'track {name}' if name else 'main'
        return [f'{recipe}: revision {revision} has the suffix of another track than {where}']
    elif name:
        revision = f'{revision}.{name}.1'
    else:
        revision = str(int(revision) + 1)
    version = f'{upstream}-{revision}'
    path.write_text(text[:match.start(1)] + version + text[match.end(2):])
    print(version)
    return []


def version_key(version):
    # The order CPS gives package versions (Version::semantic in
    # src/model/version.rs): the epoch numerically, then the upstream
    # version and the revision token by token.
    epoch, _, release = version.rpartition(':')
    upstream, dash, revision = release.rpartition('-')
    if not dash or not all(part.isdigit() for part in revision.split('.')):
        upstream, revision = release, '0'

    def tokens(part):
        # ~ < a - before a letter < the end < numbers < letters < separators.
        out = []
        for number, tilde, pre, letter, separator in re.findall(
                r'(\d+)|(~)|(-(?=[A-Za-z]))|([A-Za-z])|(.)', part):
            if number:
                out.append((3, int(number)))
            elif tilde:
                out.append((0,))
            elif pre:
                out.append((1,))
            elif letter:
                out.append((4, letter))
            else:
                out.append((5, separator))
        return out + [(2,)]

    return int(epoch or 0), tokens(upstream), tokens(revision)


def newest_first(recipe, repos):
    text = recipe.read_text()
    version = re.search(r'^    version "([^"]+)"', text, re.M).group(1)
    names = set()
    for manifest in re.findall(r'^    manifest "([^"]+)"', text, re.M):
        match = re.search(r'^package "([^"]+)"', (recipe.parent / manifest).read_text(), re.M)
        names.add(match.group(1))
    problems = []
    for repo in repos:
        if not (repo / 'current').is_file():
            problems.append(f'{repo} has no catalog; a newer track must be built on this machine')
            continue
        newest = {}
        for name, other in repo_packages(repo):
            if name in names and (name not in newest or version_key(other) > version_key(newest[name])):
                newest[name] = other
        for name in sorted(newest):
            if version_key(newest[name]) <= version_key(version):
                problems.append(f'{name} {version} is not older than {newest[name]} in {repo}')
    return problems


def main(argv):
    command, args = (argv[0], argv[1:]) if argv else ('', [])
    flags = {a for a in args if a.startswith('--')}
    args = [a for a in args if not a.startswith('--')]
    if command == 'plan' and len(args) >= 2 and flags <= {'--all'}:
        problems = plan(args[0], args[1], '--all' in flags, args[2:])
    elif command == 'attestation' and len(args) == 2 and flags <= {'--complete'}:
        problems = attestation(Path(args[0]), args[1], '--complete' in flags)
    elif command == 'compare' and len(args) == 2 and not flags:
        problems = compare(Path(args[0]), Path(args[1]))
    elif command == 'published' and len(args) == 1 and not flags:
        problems = published(args[0])
    elif command == 'stale' and len(args) == 2 and not flags:
        problems = stale(Path(args[0]), args[1])
    elif command == 'bump' and len(args) == 1 and not flags:
        problems = bump(args[0])
    elif command == 'newest-first' and len(args) >= 1 and not flags:
        problems = newest_first(Path(args[0]), [Path(repo) for repo in args[1:]])
    else:
        sys.exit(__doc__)
    for problem in problems:
        print(problem, file=sys.stderr)
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
