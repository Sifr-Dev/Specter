# Verification

## Gates

```console
$ make
g++ -O2 -std=c++17 -Wall -Wextra -o specter main.cpp
$ make test
193 checks, 0 failures
$ make test-sanitize
193 checks, 0 failures
```

CI (`.github/workflows/ci.yml`) runs the same three commands. `test-sanitize`
builds the harness and the binary with `-fsanitize=address,undefined`, so the
parsing, framing, statistics and classification paths run with both sanitizers
active.

## What the 193 checks cover

- Target parsing: `host:port`, `[ipv6]:port`, a missing port, an empty host and a
  non-numeric port.
- Argument parsing: `-n` above the 1,000,000 cap, `-t` with a bad value, unknown
  flags, and the usage exit code.
- HTTP request framing: the fixed HTTP/1.0 request with `Connection: close`.
- JSON escaping for target strings, then the JSON shape itself.
- Percentile summary against hand-computed values, including the nearest-rank
  rule `round(q · (n − 1))` and the single-sample case.
- Failure classification: refused, network unreachable, reset, peer close and
  deadline expiry.

## Diagnostics against a real socket

These cases fork a fixture server on loopback and run the built binary against
it, so the reported cause is the one the kernel gave: a peer FIN, an abortive
close with RST, a one-byte answer, and a silent peer past the deadline.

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

## Successful run and JSON

```console
$ ./specter 127.0.0.1:8899 -n 20 --http
specter 127.0.0.1:8899  ok=20/20 connected=20 first_byte_ok=20
  connect    min 0.017  p50 0.020  p90 0.026  p99 0.072  max 0.072  mean 0.024 ms
  first_byte min 0.053  p50 0.086  p90 0.118  p99 0.172  max 0.172  mean 0.088 ms
$ echo $?
0

$ ./specter 127.0.0.1:8899 -n 5 --http --json | jq -c .
{"target":"127.0.0.1:8899","count":5,"ok":5,"connected":5,"first_byte_ok":5,"connect":{"min":0.020,"p50":0.027,"p90":0.071,"p99":0.071,"max":0.071,"mean":0.036},"first_byte":{"min":0.093,"p50":0.108,"p90":0.176,"p99":0.176,"max":0.176,"mean":0.123}}
```

The server for that run was `python3 -m http.server 8899 --bind 127.0.0.1`.
