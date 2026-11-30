#!/usr/bin/env python3
"""Helpers for the stages of tools/build.sh; see docs/bootstrap.md.

usage: tools/stage.py plan ORDER_JSON WORK [--all] [CATEGORY/NAME...]
       tools/stage.py attestation BUNDLE PUBLISHER [--complete]
       tools/stage.py compare BUNDLE STAGE2_BUNDLE
       tools/stage.py published BUNDLES
       tools/stage.py stale BUNDLE PUBLISHER BUNDLES ORDER_JSON RECIPE [--absent]
       tools/stage.py bump RECIPE

plan: print the recipes of `cps recipe order --json` output that a stage
builds, in build order: the targets and everything they need, that is the
recipes they follow and the producers of their bootstrap requests. The
targets are the named recipes; without names, every recipe that is not an
unbuilt draft ("Not built in this tree yet"); with --all, every recipe.

attestation: every ordinary (ordered) toolchain request of the bundle's
recipe must resolve from PUBLISHER, the stage's own publisher. With
--complete, no bootstrap request may be absent. A producer that failed
under --keep-going thus cannot hand its dependents a previous stage's
package, and stage 2 cannot publish a package built without one of its
bootstrap requests.

compare: the two bundles must have the same expanded manifests and payload
files, compared by SHA-256. Prints the files that differ.

published: write BUNDLES/../published.tsv, the package versions that the
published bundles under BUNDLES provide.

stale: a published bundle of RECIPE (a recipe path of ORDER_JSON) is stale
when its toolchain used a package from PUBLISHER at a version that the
stage has since replaced, as after a fix to its producer. The packages of
RECIPE and of the recipes after it in the build order do not count: they
reach its toolchain only through a bootstrap request, and rebuilding RECIPE
is what replaced them, so counting them would rebuild the cycle forever. With --absent, a bootstrap request that was absent but is now
published also makes it stale. Prints the reasons.

bump: increase the revision of RECIPE's version by one.
"""
import base64
import hashlib
import json
import re
import sys
from pathlib import Path

DRAFT = 'Not built in this tree yet'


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
    for target in targets:
        if target not in by_dir:
            sys.exit(f'no recipe {target}')
    if not targets:
        targets = [d for d, entry in by_dir.items()
                   if everything or DRAFT not in Path(entry['recipe']).read_text()]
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


def published(bundles):
    bundles = Path(bundles)
    rows = []
    for stamp in sorted(bundles.glob('*.published')):
        bundle = bundles / stamp.name.removesuffix('.published')
        for manifest in sorted((bundle / 'manifests').rglob('*.kdl')):
            head = manifest.read_text().splitlines()[1]
            match = re.match(r'package "([^"]+)" .*? version="([^"]+)"', head)
            if match:
                rows.append(f'{match.group(1)}\t{match.group(2)}\n')
    (bundles.parent / 'published.tsv').write_text(''.join(rows))
    return []


def downstream(order_json, recipe):
    """The packages of RECIPE and of the recipes after it in the build order.

    Ordered requests resolve to earlier recipes, so a package of a later
    recipe reaches RECIPE's toolchain only through a bootstrap request, as
    the recipes in build/base's closure reach each other.
    """
    order = json.loads(Path(order_json).read_text())
    recipes = [entry['recipe'] for entry in order]
    if recipe not in recipes:
        sys.exit(f'{order_json}: no recipe {recipe}')
    return {package for entry in order[recipes.index(recipe):] for package in entry['packages']}


def stale(bundle, publisher, bundles, order_json, recipe, absent_too):
    table = Path(bundles).parent / 'published.tsv'
    versions = dict(line.split('\t') for line in table.read_text().splitlines()) if table.exists() else {}
    toolchain = statement(bundle)['predicate']['toolchain']
    ignored = downstream(order_json, recipe)
    reasons = []
    for name, package in sorted(toolchain['package_manifests'].items()):
        now = versions.get(name)
        if package['publisher'] == publisher and name not in ignored and now and now != package['version']:
            reasons.append(f'built with {name} {package["version"]}, now {now}')
    if absent_too:
        for name in toolchain.get('absent_bootstrap_packages', []):
            if name in versions:
                reasons.append(f'built without {name}, now {versions[name]}')
    for reason in reasons:
        print(reason)
    return []


def bump(recipe):
    path = Path(recipe)
    text = path.read_text()
    match = re.search(r'^    version "([^"]+)-(\d+)"', text, re.M)
    if not match:
        return [f'{recipe}: no version node with a revision']
    version = f'{match.group(1)}-{int(match.group(2)) + 1}'
    path.write_text(text[:match.start(1)] + version + text[match.end(2):])
    print(version)
    return []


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
    elif command == 'stale' and len(args) == 5 and flags <= {'--absent'}:
        problems = stale(Path(args[0]), args[1], args[2], args[3], args[4], '--absent' in flags)
    elif command == 'bump' and len(args) == 1 and not flags:
        problems = bump(args[0])
    else:
        sys.exit(__doc__)
    for problem in problems:
        print(problem, file=sys.stderr)
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
