# system/bubblewrap

- Upstream: https://github.com/containers/bubblewrap
- Releases: https://github.com/containers/bubblewrap/releases
- Source: GitHub's archive of the `v0.13.1` tag (codeload endpoint).

CPS runs its build sandbox with `bwrap`, so this package is part of what
an installed CPS needs.

## Build

Manual pages and SELinux support are off (`-Dman=disabled
-Dselinux=disabled`); the reason is not recorded. The completions go to
the standard bash and zsh directories, and the build adds hardening flags
(`_FORTIFY_SOURCE=3`, full RELRO).

## Tests

The CPS worker blocks nested user namespaces, so only the upstream
`test-utils` suite runs here, followed by `bwrap --version`. Namespace
isolation is checked outside the worker, in the image smoke test; see
`docs/lfs-migration.md`.
