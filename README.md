<div align="center">

<img src="assets/banner.svg" alt="Specter — TCP and HTTP first-byte latency prober" width="100%">

# Specter

**Zero-dependency TCP and HTTP first-byte latency prober in C++17.**

<p>
  <img alt="C++17" src="https://img.shields.io/badge/C%2B%2B-17-00599C?style=for-the-badge&logo=cplusplus&logoColor=white&labelColor=05070a">
  <img alt="Build: make" src="https://img.shields.io/badge/BUILD-MAKE-c8cdd7?style=for-the-badge&labelColor=05070a">
  <img alt="Checks: 193 passing" src="https://img.shields.io/badge/CHECKS-193_PASSING-39c5cf?style=for-the-badge&labelColor=05070a">
  <img alt="License MIT" src="https://img.shields.io/badge/LICENSE-MIT-2ea043?style=for-the-badge&labelColor=05070a">
  <img alt="CI" src="https://github.com/Sifr-Dev/Specter/actions/workflows/ci.yml/badge.svg">
</p>

</div>

> Specter (formerly `wireprobe`) opens a socket, waits for the answer, and reports
> what the wire actually did — including the difference between a timeout, a
> reset, and a peer that closed.

## What it is

Specter is a single-binary C++17 command-line prober. For each sample it measures
TCP connect time, and with `--http` the time to the first byte of an HTTP
response. Results are summarised as min/p50/p90/p99/max/mean, either as a human
table or as JSON. It links only libc and the POSIX socket API: no libcurl, no TLS
stack, no build system beyond `make`.

The installed command keeps its original name, `sifrprobe`, so existing scripts
continue to work. The product name is Specter and the repository is
`Sifr-Dev/Specter` (the former `wireprobe` URL redirects).

## Current capabilities

- **TCP connect latency** over IPv4, IPv6 and hostnames resolved once per run
  (`getaddrinfo` in `main.cpp`); bracketed IPv6 targets such as `[::1]:8080` are
  parsed by `parse_target` in `probe.hpp`.
- **HTTP first-byte latency** with a fixed HTTP/1.0 request and
  `Connection: close` (`http_get_request`, `probe.hpp`).
- **Percentile summary** using the nearest-order-statistic definition
  `round(q · (n − 1))` (`summarize`, `stats.hpp`).
- **Machine-readable output** with a stable JSON shape (`--json`), including
  escaped target strings (`json_escape`, `probe.hpp`).
- **Per-sample diagnostics** that name the failing phase and the actual cause —
  refused, network/host unreachable, reset, peer close, deadline expiry
  (`describe_failure`, `probe.hpp`).
- **Bounded arguments** — `-n` is capped at 1,000,000 samples and invalid
  arguments exit with code 2 before any network call (`main.cpp`).
- **Non-zero exit on partial failure**, so a caller cannot mistake transport
  connectivity for a completed request (`main.cpp`).
- **No third-party dependencies** — `make` invokes only the C++ compiler.
- **Deterministic test harness** of 193 checks, run natively and under
  AddressSanitizer + UBSan (`tests/verify.cpp`).

## Quick start

```sh
git clone https://github.com/Sifr-Dev/Specter.git
cd wireprobe
make
./sifrprobe 127.0.0.1:8899 -n 20 --http
```

A local server to probe against:

```sh
python3 -m http.server 8899 --bind 127.0.0.1 &
./sifrprobe 127.0.0.1:8899 -n 20 --http --json | jq .first_byte.p99
```

The port is mandatory: `host:port`, or `[ipv6-address]:port`. A bare host is
rejected with exit code 2.

## Verification

```sh
make                # build
make test           # 193 checks
make test-sanitize  # same harness under ASan + UBSan
```

Observed on this machine (2025-01-06; AMD Ryzen 7 7435HS, Linux 7.3.4, GCC
16.2.1):

```text
$ make test
193 checks, 0 failures
$ make test-sanitize
193 checks, 0 failures
```

The harness covers argument and target parsing, JSON escaping, request framing,
percentile statistics, and failure classification. The diagnostics cases drive
the real binary over a loopback socket with a fork-based fixture server: peer
FIN, abortive close (RST), one-byte answer, and a silent peer past the deadline.
CI (`.github/workflows/ci.yml`) runs `make`, `make test` and
`make test-sanitize`.

## Architecture

| File | Responsibility |
|---|---|
| `main.cpp` | CLI parsing, non-blocking connect/send/receive loop, output formatting |
| `probe.hpp` | Pure target parsing, JSON escaping, HTTP request framing, failure classification |
| `stats.hpp` | Percentile summary over a sample vector |
| `tests/verify.cpp` | Deterministic assertions plus loopback fixture-server diagnostics |

The network path uses `O_NONBLOCK` sockets, `poll`-style waits and an absolute
deadline per sample; the pure parsing and classification logic lives in
`probe.hpp` so it can be tested without opening a socket.

## Benchmarks

Loopback only — this measures the prober's own overhead plus the kernel's
loopback path, not a real network.

- **Hardware:** AMD Ryzen 7 7435HS (8C/16T), 15 GiB RAM, Linux 7.3.4-zen2 x86_64.
- **Workload:** `python3 -m http.server 8899 --bind 127.0.0.1`, HTTP/1.0 GET.
- **Sample size:** 20 sequential samples, default 2000 ms timeout.
- **Methodology:** one run of `./sifrprobe 127.0.0.1:8899 -n 20 --http`; times in
  milliseconds; no warm-up discarded.

```text
sifrprobe 127.0.0.1:8899  ok=20/20 connected=20 first_byte_ok=20
  connect    min 0.027  p50 0.038  p90 0.060  p99 0.078  max 0.078  mean 0.040 ms
  first_byte min 0.443  p50 1.448  p90 2.083  p99 4.507  max 4.507  mean 1.333 ms
```

Limitations: loopback numbers are dominated by process scheduling and the
Python test server; they say nothing about wide-area latency. Samples are
sequential, so there is no concurrency effect to measure.

## Limitations

- One target per invocation; no multi-target or concurrent sampling.
- HTTP/1.0 GET to `/` only. No TLS, no other methods, no header control.
- Timing is wall-clock around socket operations; it is not a kernel-bypass or
  hardware-timestamp measurement.
- DNS is resolved once per run; the next address is only tried if the previous
  one fails to connect within the sample.
- No histogram, CSV, or percentile interpolation beyond the nearest-rank rule.
- The loopback diagnostics tests require POSIX `fork`; the harness is
  Linux/macOS oriented.

## Roadmap (NOT IMPLEMENTED)

- TLS handshake timing (would require a TLS stack or a dlopen'd OpenSSL).
- Concurrent in-flight samples behind a `-c` concurrency flag.
- Multi-target runs from a file, with per-target exit aggregation.
- CSV/histogram output and configurable percentile sets.
- Renaming the installed binary to `specter` while keeping `sifrprobe` as an
  alias.

## License

MIT. See [LICENSE](LICENSE).
