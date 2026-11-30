#!/usr/bin/env python3
"""Give host seed files the identities of their eventual source replacements."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess


OWNERS = {
    "glibc": "system/glibc", "linux-api-headers": "devel/linux-headers",
    "gcc": "devel/gcc", "gcc-libs": "system/gcc-libs",
    "binutils": "devel/binutils", "bash": "system/bash",
    "coreutils": "system/coreutils", "gawk": "system/gawk",
    "grep": "system/grep", "sed": "system/sed", "diffutils": "system/diffutils",
    "findutils": "system/findutils", "tar": "system/tar", "gzip": "system/gzip",
    "make": "devel/make", "patch": "devel/patch", "pkgconf": "devel/pkgconf",
    "gmp": "library/gmp", "mpfr": "library/mpfr", "libmpc": "library/mpc",
    "mpc": "library/mpc", "attr": "library/attr", "acl": "library/acl",
    "libcap": "library/libcap", "libcap-ng": "library/libcap-ng",
    "libxcrypt": "library/libxcrypt", "readline": "library/readline",
    "ncurses": "library/ncurses", "openssl": "library/openssl",
    "libelf": "library/libelf", "elfutils": "library/libelf",
    "libffi": "library/libffi", "expat": "library/expat",
    "pcre2": "library/pcre2", "libunistring": "library/libunistring",
    "zlib": "library/zlib", "zlib-ng": "library/zlib",
    "python": "devel/python", "perl": "devel/perl",
    "meson": "devel/meson", "ninja": "devel/ninja",
    "gperf": "devel/gperf", "bc": "devel/bc", "m4": "devel/m4",
    "bison": "devel/bison", "flex": "devel/flex", "cpio": "system/cpio",
    "kmod": "system/kmod", "util-linux": "system/util-linux",
    "util-linux-libs": "system/util-linux",
}
MODULES = {
    "mesonbuild": "devel/meson", "packaging": "library/python-packaging",
    "markupsafe": "library/python-markupsafe", "jinja2": "library/python-jinja2",
    "elftools": "library/python-pyelftools",
}
COMMANDS = {"gperf": "devel/gperf", "bc": "devel/bc", "meson": "devel/meson",
            "python": "devel/python", "python3": "devel/python"}


def run(*args):
    return subprocess.check_output([str(a) for a in args], text=True)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    for name in ("cps", "work", "repo", "key", "manifests"):
        p.add_argument("--" + name, required=True, type=Path)
    args = p.parse_args()
    owners = {}
    for line in run("pacman", "-Ql").splitlines():
        owner, path = line.split(" ", 1)
        if not path.endswith("/"):
            owners[path.lstrip("/")] = owner
    merged = args.work / "split-root"
    memberships = {}
    for layer in ("seed-c", "elf-runtime", "seed-meson", "seed-kernel"):
        tree = args.work / layer
        for source in sorted(tree.rglob("*")):
            if source.is_dir() and not source.is_symlink():
                continue
            path = source.relative_to(tree).as_posix()
            if path == "lib64/ld-linux-x86-64.so.2" or path == "bin/bash":
                continue
            if path == "bin/sh":
                path = "usr/bin/bash"
            for prefix, replacement in (("usr/lib64/", "usr/lib/"), ("lib64/", "usr/lib/"),
                                        ("lib/", "usr/lib/"), ("usr/sbin/", "usr/bin/")):
                if path.startswith(prefix):
                    path = replacement + path[len(prefix):]
                    break
            target = merged / path
            target.parent.mkdir(parents=True, exist_ok=True)
            if target.exists() or target.is_symlink():
                if source.is_file() and not source.is_symlink() and target.is_file() and source.read_bytes() == target.read_bytes():
                    continue
                raise RuntimeError(f"seed layers share {path}")
            if source.is_symlink():
                target.symlink_to(source.readlink())
            else:
                shutil.copy2(source, target)
            memberships[path] = layer
    sh = merged / "usr/bin/sh"
    sh.symlink_to("bash")
    memberships["usr/bin/sh"] = "seed-c"
    components = {}
    for path, layer in memberships.items():
        owner = owners.get(path, "")
        if "/site-packages/" in path:
            module = path.split("/site-packages/", 1)[1].split("/", 1)[0]
            name = MODULES.get(module, OWNERS.get(owner, "build/seed-python-extras"))
        elif path.startswith("usr/lib/python"):
            name = "devel/python"
        elif Path(path).name.startswith(("libgcc_s.so", "libstdc++.so", "libatomic.so")):
            name = "system/gcc-libs"
        elif owner in ("bzip2", "xz", "zstd"):
            name = ("library/" if path.startswith(("usr/lib/", "usr/include/")) else "system/") + owner
        elif path.startswith("usr/bin/") and Path(path).name in COMMANDS:
            name = COMMANDS[Path(path).name]
        else:
            name = OWNERS.get(owner, "build/seed-extra-libraries")
        if layer == "elf-runtime":
            name = "system/gcc-libs" if "libgcc_s" in path else "system/glibc"
        components.setdefault(name, []).append(path)
    fs = args.work / "components/system-filesystem"
    fs.mkdir(parents=True)
    for path, target in {"bin": "usr/bin", "sbin": "usr/bin", "lib": "usr/lib",
                         "lib64": "usr/lib", "usr/sbin": "bin", "usr/lib64": "lib"}.items():
        link = fs / path
        link.parent.mkdir(parents=True, exist_ok=True)
        link.symlink_to(target)

    def publish(name, tree, requires):
        manifest = run(args.cps, "manifest", "generate", "--proto", tree,
                       "--publisher", "seed", "--version", "1.0.0-0", "--arch", "x86_64",
                       name)
        lines = manifest.splitlines()
        # An empty tree, such as the build/base bundle, has no child block.
        if not lines[1].endswith(" {"):
            lines[1] += " {"
            lines.append("}")
        lines[1] = lines[1].removesuffix(" {") + ' summary="Stage 0 seed: untrusted host toolchain" {'
        additions = [f"    require {json.dumps(dep)}" for dep in sorted(requires)]
        if name == "system/bash":
            additions.append('    mediate "usr/bin/sh" group="sh" priority=50')
        lines[2:2] = additions
        path = args.manifests / (name.replace("/", "-") + ".kdl")
        path.write_text("\n".join(lines) + "\n")
        subprocess.run([str(args.cps), "publish", "manifests", "--repo", str(args.repo),
                        "--proto", str(tree), "--key", str(args.key), str(path)], check=True)

    publish("system/filesystem", fs, [])
    for name, paths in sorted(components.items()):
        tree = args.work / "components" / name.replace("/", "-")
        tree.mkdir(parents=True, exist_ok=True)
        for path in paths:
            source, target = merged / path, tree / path
            target.parent.mkdir(parents=True, exist_ok=True)
            if source.is_symlink():
                target.symlink_to(source.readlink())
            else:
                source.rename(target)
        publish(name, tree, ["system/filesystem"])
    # build/base stands in for the source-built bundle of the same name
    # until stage 1 has built it. It requires every component, so stage 1
    # recipes see the whole seed through their bootstrap request for it.
    tree = args.work / "bundle-base"
    tree.mkdir()
    publish("build/base", tree, set(components) | {"system/filesystem"})


if __name__ == "__main__":
    main()
