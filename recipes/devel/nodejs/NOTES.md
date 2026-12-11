# devel/nodejs

- Upstream: https://nodejs.org/
- Releases: https://nodejs.org/dist/
- Source: Node.js's release server. This recipe tracks the 26.x LTS series.
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/general/nodejs.html

## Build

BLFS's shared libraries and system ICU. Node 26.14 includes the V8 changes
for ICU 79. OpenSSL uses the system CA store. The runtime and headers go in
`devel/nodejs`, and the CLI shipped with the source goes in `devel/npm`.

## Tests

Run the upstream assertion, hash, HTTP, ICU and zlib tests with the built
runtime. The full suite includes host-specific and network-dependent tests.
The installed npm launcher checks that it resolves the staged Node binary.
