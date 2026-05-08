<div align="center">

<img src="assets/negative-mark.svg" alt="Negative mark" width="64">

<img src="assets/banner.svg" alt="Specter — TCP and HTTP first-byte latency prober" width="100%">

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
  <img alt="Checks: 193 passing" src="https://img.shields.io/badge/CHECKS-193_PASSING-39c5cf?style=for-the-badge&labelColor=05070a">
  <img alt="License MIT" src="https://img.shields.io/badge/LICENSE-MIT-2ea043?style=for-the-badge&labelColor=05070a">
  <img alt="CI" src="https://github.com/Sifr-Dev/Specter/actions/workflows/ci.yml/badge.svg">
</p>

<p align="center"><a href="README.ar.md">العربية</a> · <strong>English</strong></p>

</div>

Measure how fast a server answers. Specter opens a TCP connection, optionally
sends an HTTP request, and reports min, median, p90, p99, max and mean times. It
also tells you why a sample failed: refused, unreachable, reset, closed by the
peer, or timed out.

## Install

No package yet. Build from source with a C++17 compiler and `make`:

```sh
git clone https://github.com/Sifr-Dev/Specter.git
cd Specter
make
```

The command is `./specter`. It needs only libc and POSIX sockets.

## Run it

```console
$ python3 -m http.server 8899 --bind 127.0.0.1 &
$ ./specter 127.0.0.1:8899 -n 20 --http
specter 127.0.0.1:8899  ok=20/20 connected=20 first_byte_ok=20
  connect    min 0.020  p50 0.036  p90 0.048  p99 0.073  max 0.073  mean 0.037 ms
  first_byte min 0.374  p50 1.238  p90 2.075  p99 3.901  max 3.901  mean 1.431 ms
```

The port is required: `host:port`, or `[ipv6-address]:port`. A bare host is
rejected with exit code 2:

```console
$ ./specter 127.0.0.1
invalid target: 127.0.0.1
$ echo $?
2
```

Ask for JSON when a script needs the number instead of the table:

```console
$ ./specter 127.0.0.1:8899 -n 20 --http --json | jq .first_byte.p99
2.203
```

## Options

```console
$ ./specter
usage: specter host:port [-n COUNT] [-t TIMEOUT_MS] [--http] [--json]
       specter [IPv6-address]:port ...
```

| Option | Meaning |
|---|---|
| `-n <count>` | Number of samples, at most 1,000,000 |
| `-t <ms>` | Per-sample deadline in milliseconds, default 2000 |
| `--http` | Also time the first byte of an HTTP response |
| `--json` | Print JSON instead of a table |

What it measures: TCP connect time per sample, and with `--http` the time to the
first byte of the response to a fixed `GET /` sent as HTTP/1.0 with
`Connection: close`. Hostnames are resolved once per run. IPv4 and IPv6 both
work.

Exit codes: non-zero when any sample fails, so a script cannot mistake a working
connection for a completed request. Bad arguments exit 2 before any network call.

```console
$ ./specter 127.0.0.1:9999 -n 3 --http
sample 1: connection refused
sample 2: connection refused
sample 3: connection refused
specter 127.0.0.1:9999  ok=0/3 connected=0 first_byte_ok=0
  connect    min 0.000  p50 0.000  p90 0.000  p99 0.000  max 0.000  mean 0.000 ms
  first_byte min 0.000  p50 0.000  p90 0.000  p99 0.000  max 0.000  mean 0.000 ms
$ echo $?
1
```

## Limits

- One target per run, and no concurrent samples.
- HTTP is `GET /` over HTTP/1.0 only. No TLS, other methods or custom headers.
- Times are wall clock around socket calls, not hardware timestamps.
- DNS is resolved once, and the next address is only tried if the previous one
  fails to connect.
- No histogram, no CSV, and no interpolated percentiles; it uses the
  nearest-rank rule.
- The diagnostics tests need POSIX `fork`, so the harness targets Linux and
  macOS.

## What it does not do

- No TLS handshake timing.
- No concurrency flag.
- No multi-target runs from a file.
- No CSV or histogram output.
- No configurable percentile set.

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

193 checks cover argument and target parsing, JSON escaping, request framing,
percentile statistics and failure classification. The diagnostics cases drive
the real binary over a loopback socket against a fork-based fixture server: peer
FIN, abortive close, a one-byte answer, and a silent peer past the deadline. CI
runs the build, the checks and the same checks under AddressSanitizer and UBSan.
The record is in [docs/verification.md](docs/verification.md), the files are
mapped in [docs/architecture.md](docs/architecture.md) and the loopback timings
are in [docs/benchmarks.md](docs/benchmarks.md).

## License

MIT, see [LICENSE](LICENSE).
