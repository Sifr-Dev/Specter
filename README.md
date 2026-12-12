<div align="center">

<p align="center"><img src="assets/brand/product.svg" alt="Specter" width="64" height="64"></p>

# Specter

```text
 ████ ████  █████  ████ █████ █████ ████
█     █   █ █     █       █   █     █   █
 ███  ████  ████  █       █   ████  ████
    █ █     █     █       █   █     █  █
████  █     █████  ████   █   █████ █   █
```

**Zero-dependency TCP and HTTP first-byte latency prober in C++17.**

<p>
  <img alt="C++17" src="https://img.shields.io/badge/C%2B%2B-17-00599C?style=for-the-badge&logo=cplusplus&logoColor=white&labelColor=05070a">
  <img alt="Build: make" src="https://img.shields.io/badge/BUILD-MAKE-c8cdd7?style=for-the-badge&labelColor=05070a">
  <img alt="Version 0.1.1" src="https://img.shields.io/badge/VERSION-0.1.1-c8cdd7?style=for-the-badge&labelColor=05070a">
  <img alt="Checks: 193 passing" src="https://img.shields.io/badge/CHECKS-193_PASSING-39c5cf?style=for-the-badge&labelColor=05070a">
  <img alt="License MIT" src="https://img.shields.io/badge/LICENSE-MIT-2ea043?style=for-the-badge&labelColor=05070a">
  <img alt="CI" src="https://github.com/Sifr-Dev/Specter/actions/workflows/ci.yml/badge.svg">
</p>

<p align="center"><a href="README.ar.md">العربية</a> · <strong>English</strong></p>

</div>

Specter opens one TCP connection at a time and reports how long the connect
took and, with `--http`, how long the server took to send the first byte of its
response to `GET /`. Over the samples it reports min, median, p90, p99, max and
mean, and when a sample fails it names the reason: refused, network or host
unreachable, reset by the peer, closed by the peer, or timed out.

It times connection setup, not a page load. It does not negotiate TLS, download
a body, or generate load, and its numbers are wall-clock measurements around
socket calls, not packet timestamps.

## Install

Build from source with two commands. A C++17 compiler and `make` are all it
needs; the only libraries are libc and the POSIX socket API.

```sh
git clone https://github.com/Sifr-Dev/Specter.git
cd Specter && make
```

The build writes `./specter`; `./specter --version` prints `specter 0.1.1`, the
version in this checkout. Build from source if the [Releases page](https://github.com/Sifr-Dev/Specter/releases) has no binary for your platform. The release workflow targets these archives:

| Archive | Platform | Linking |
|---|---|---|
| `specter-linux-x86_64.tar.gz` | Linux x86_64 | static |
| `specter-linux-aarch64.tar.gz` | Linux aarch64 | static |
| `specter-macos-arm64.tar.gz` | macOS Apple silicon | system libraries |
| `specter-macos-x86_64.tar.gz` | macOS Intel | system libraries |

The Linux archives are single statically linked executables. macOS does not
support fully static executables, so those archives link only against the
system libraries that ship with the operating system. For prebuilt downloads, verify the archive against `SHA256SUMS` from the same release.

## Run it

Start a local server, then measure it. This is the captured output of the two
commands shown:

```console
$ python3 -m http.server 8899 --bind 127.0.0.1 &
$ ./specter 127.0.0.1:8899 -n 20 --http
specter 127.0.0.1:8899  ok=20/20 connected=20 first_byte_ok=20
  connect      min 0.017 p50 0.021 p90 0.032 p99 0.058 max 0.058 mean 0.025 ms
  first_byte   min 0.053 p50 0.103 p90 0.129 p99 0.156 max 0.156 mean 0.098 ms
```

The `connect` row is time from `connect()` to an established connection. The
`first_byte` row is time from the established connection to the first byte of
the response, after the request is sent. Both rows are in milliseconds, and the
table is 78 columns wide so it fits an 80-column terminal.

The port is required: `host:port`, or `[ipv6-address]:port`. A bare host is
rejected with exit code 2:

```console
$ ./specter 127.0.0.1
invalid target: 127.0.0.1
$ echo $?
2
```

A failed sample is reported on stderr with the phase and the cause the kernel
or the peer delivered, and the run still prints its summary:

```console
$ ./specter 127.0.0.1:9999 -n 3 --http
sample 1: connection refused
sample 2: connection refused
sample 3: connection refused
specter 127.0.0.1:9999  ok=0/3 connected=0 first_byte_ok=0
  connect      min 0.000 p50 0.000 p90 0.000 p99 0.000 max 0.000 mean 0.000 ms
  first_byte   min 0.000 p50 0.000 p90 0.000 p99 0.000 max 0.000 mean 0.000 ms
$ echo $?
1
```

Ask for JSON when a script needs the numbers instead of the table:

```console
$ ./specter 127.0.0.1:8899 -n 5 --http --json | jq -c .
{"target":"127.0.0.1:8899","count":5,"ok":5,"connected":5,"first_byte_ok":5,"connect":{"min":0.019,"p50":0.023,"p90":0.059,"p99":0.059,"max":0.059,"mean":0.030},"first_byte":{"min":0.078,"p50":0.097,"p90":0.119,"p99":0.119,"max":0.119,"mean":0.096}}
```

## Options

```console
$ ./specter
usage: specter host:port [-n COUNT] [-t TIMEOUT_MS] [--http] [--json]
       specter [IPv6-address]:port ...
       specter --version
```

| Option | Meaning |
|---|---|
| `-n <count>` | Number of samples, at most 1,000,000 |
| `-t <ms>` | Per-sample deadline in milliseconds, default 2000 |
| `--http` | Also time the first byte of an HTTP response |
| `--json` | Print JSON instead of a table |
| `--version` | Print `specter 0.1.1` and exit |

## What it measures

- TCP connect time per sample, from the `connect()` call to a writable socket
  with no pending error.
- With `--http`, time from the established connection to the first byte of the
  response, including the time to send the request.
- Summary statistics per phase: min, p50, p90, p99, max and mean, using the
  nearest-rank rule `round(q * (n - 1))` with no interpolation.
- The failure phase and cause for every sample that did not complete: refused,
  network unreachable, host unreachable, reset, peer close, or deadline expiry.
- IPv4 and IPv6 targets, given as a hostname or a literal address.

## What it does not

- **No TLS handshake timing.** Specter never performs a TLS handshake. Against
  port 443 it can time the TCP connect, but the `first_byte` row measures a
  plaintext request against a TLS endpoint and tells you nothing about TLS.
- **Not a load generator.** Samples are strictly sequential. There is no
  concurrency flag, no request rate, no throughput measurement and no way to
  open many connections at once.
- **Not a full HTTP client.** The request is a fixed `GET /` in HTTP/1.0 with
  `Connection: close`. No other method, path, header, redirect or body is
  supported, and the response body is never read.
- **Not a packet-level measurement.** Times come from the process clock around
  socket calls. Kernel queueing, scheduling and the clock's resolution are part
  of every number.
- **Not a continuous monitor.** One run measures one target for `-n` samples and
  exits.

## Limits

- One target per run. Multi-target runs from a file are not supported.
- DNS is resolved once at startup. The next address is tried only when the
  previous one fails to connect, so a mid-run DNS change is not seen.
- A sample's connect, send and receive share one absolute deadline, set by
  `-t`. The whole sample is bounded by that value, not each phase separately.
- A `recv()` of zero before the first byte is a peer close, not a timeout. A
  deadline expiry is reported as a timeout only when the wait itself expired.
- Percentiles use nearest rank. There is no histogram, no CSV output and no
  configurable percentile set.
- The verification harness forks loopback servers, so it targets Linux and
  macOS. Windows is not supported.
- The Linux release binary is statically linked. glibc resolves hostnames
  through NSS modules loaded at run time, so if those modules do not match the
  build glibc, pass a numeric address instead of a hostname.
- Loopback numbers in this repository measure the prober and the kernel
  loopback path. They say nothing about wide-area latency.

## Exit codes

| Code | Meaning |
|---|---|
| `0` | Every sample succeeded. With `--http`, every sample received a byte. |
| `1` | At least one sample failed, or a name could not be resolved. |
| `2` | Bad arguments or a bad target, before any network call. |

## Testing

```sh
make
make test
make test-sanitize
```

```console
$ make test
193 checks, 0 failures

$ make test-sanitize
193 checks, 0 failures
```

The checks cover target and argument parsing, JSON escaping, HTTP request
framing, percentile statistics and failure classification. The diagnostics
cases drive the real binary over a loopback socket against a fork-based fixture
server: a peer FIN, an abortive close with RST, a one-byte answer, and a silent
peer past the deadline. CI runs the build, the checks and the same checks under
AddressSanitizer and UBSan. The record is in
[docs/verification.md](docs/verification.md), the design in
[docs/architecture.md](docs/architecture.md), and the boundaries in
[docs/limits.md](docs/limits.md). An Arabic edition of these pages lives in
[docs/ar/](docs/ar/).

<p align="center"><picture><source media="(prefers-color-scheme: light)" srcset="assets/brand/lockup-horizontal-light.svg"><img src="assets/brand/lockup-horizontal-dark.svg" alt="Sifr" width="240"></picture><br><sub><a href="https://sifr.is-a.dev/p/specter/">Specter</a> · part of <a href="https://sifr.is-a.dev">Sifr</a> · <a href="assets/brand/README.md">Brand assets</a></sub></p>

## License

MIT, see [LICENSE](LICENSE). Copyright (c) 2026 Mohamed Salahy.
