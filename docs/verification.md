# Verification

**English** | [العربية](ar/verification.md)

## Gates

```console
$ make
g++ -DSPECTER_VERSION='"0.1.1"' -O2 -std=c++17 -Wall -Wextra -o specter main.cpp
$ make test
193 checks, 0 failures
$ make test-sanitize
193 checks, 0 failures
```

`make test` builds the deterministic harness and runs it against the freshly
built binary. `make test-sanitize` rebuilds both the harness and the binary with
`-fsanitize=address,undefined`, so parsing, framing, statistics, classification
and the network path run with AddressSanitizer and UBSan active.

CI (`.github/workflows/ci.yml`) runs the same three commands on every push and
pull request. A tagged release points at a commit that passed them.

## What the 193 checks cover

- Target parsing: `host:port`, `[ipv6]:port`, an empty host, a missing port, a
  non-numeric port, and a reused `Target` that must not keep the previous port.
- Argument parsing: `-n` above the 1,000,000 cap, `-t` with a bad value, unknown
  flags, and the usage exit code.
- HTTP request framing: the fixed HTTP/1.0 request with `Connection: close`.
- JSON escaping of the target string, and the JSON object shape.
- Percentile summary against hand-computed values, including the nearest-rank
  rule `round(q * (n - 1))` and the single-sample case.
- Failure classification: refused, network unreachable, host unreachable,
  reset, peer close and deadline expiry, including the rule that a zero errno
  is not a timeout.
- Diagnostic rendering for each phase and cause.
- CLI checks against the built binary: argument and target errors that must exit
  before any DNS lookup or socket call, plus a refused loopback connect that
  must be diagnosed rather than silently counted as zero.

## Diagnostics against a real socket

These cases run the built binary against loopback, so the diagnostic comes from
the kernel or the peer rather than from a stub. All but the refused case fork a
fixture server; the refused case uses a closed loopback port. The observed
lines:

```console
[cli: a refused loopback connect is diagnosed, not silently zeroed]
  observed diagnostic: connection refused

[loopback: a peer FIN before the first byte is 'closed by peer', not a timeout]
  observed diagnostic: sample 1: connection closed by peer before first byte

[loopback: an abortive close (RST) is diagnosed as a reset, not a timeout]
  observed diagnostic: sample 1: connection reset by peer before first byte

[loopback: a holding peer hits the deadline and reports first-byte timeout]
  observed diagnostic: sample 1: first byte timed out after 250 ms
```

The holding-peer case also asserts that the whole run finished in under 1500
ms, so the deadline is enforced instead of waited out. A separate case confirms
that only the failing sample is blamed and later successful samples do not
inherit its diagnostic.

## Loopback baseline

Loopback only: these numbers measure the prober's own overhead plus the kernel
loopback path, not a real network.

- **Machine:** AMD Ryzen 7 7435HS (8 cores, 16 threads), 15 GiB RAM, Linux
  7.3.6-zen1-1-zen, GCC 16.2.1, `-O2 -std=c++17`.
- **Workload:** `python3 -m http.server 8899 --bind 127.0.0.1`, HTTP/1.0 `GET /`.
- **Sample size:** 20 sequential samples with the default 2000 ms deadline.
- **Method:** one run of `./specter 127.0.0.1:8899 -n 20 --http`, milliseconds,
  no discarded warm-up.

```text
specter 127.0.0.1:8899  ok=20/20 connected=20 first_byte_ok=20
  connect      min 0.017 p50 0.021 p90 0.032 p99 0.058 max 0.058 mean 0.025 ms
  first_byte   min 0.053 p50 0.103 p90 0.129 p99 0.156 max 0.156 mean 0.098 ms
```

The first-byte figures include the Python server's request handling and the
kernel's scheduling of two processes, so they are dominated by the fixture, not
by Specter. They are a sanity baseline for regressions, not a performance claim.

To repeat:

```sh
make
python3 -m http.server 8899 --bind 127.0.0.1 &
./specter 127.0.0.1:8899 -n 20 --http
```
