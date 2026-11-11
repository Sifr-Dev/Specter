# Limits

**English** | [العربية](ar/limits.md)

Specter answers one question: how long does this target take to accept a
connection, and with `--http`, how long does it take to send one byte back. The
boundaries below follow from that design.

## Scope

- **No TLS handshake timing.** The tool never performs a TLS handshake. A
  target on port 443 can be measured for TCP connect time, but the `first_byte`
  row sends a plaintext request to a TLS endpoint and describes nothing about
  the handshake, the certificate or the negotiated protocol.
- **Not a load generator.** Samples are sequential and there is one socket at a
  time. There is no concurrency, no request rate, no duration, no connection
  reuse and no throughput figure. It cannot show how a server behaves under
  load, only how one connection at a time behaves.
- **One target per run.** Addresses come from a single hostname, and a file of
  targets is not accepted. Run the binary in a loop when several targets are
  needed.
- **Fixed HTTP request.** The request is `GET /` over HTTP/1.0 with
  `Connection: close`. Other paths, methods, headers, redirects and bodies are
  out of scope, and the response body is never read.
- **No continuous monitoring.** A run collects `-n` samples and exits. It writes
  no time series and keeps no state between runs.

## Measurement

- **Wall clock, not hardware time.** Timestamps come from
  `std::chrono::steady_clock` around syscalls. Scheduler delay, the kernel's
  wake-up granularity and the clock resolution are part of every number.
- **One deadline per sample.** Connect, request send and first byte share the
  `-t` budget. A slow connect leaves less time for the response, and a sample
  that spends the whole budget connecting is reported as a connect timeout.
- **DNS is resolved once.** The address list is fetched at startup. A record
  change during a run is not observed. The next address is tried only when the
  previous one fails to connect, so a successful first address masks a broken
  second one.
- **Nearest-rank percentiles.** No interpolation between samples. With few
  samples, p90 and p99 often equal the maximum.
- **No histogram or CSV.** The table and the JSON object are the only outputs.

## Platforms

- POSIX sockets only. Linux and macOS are supported; Windows is not.
- The verification harness forks loopback servers, so `make test` also needs a
  POSIX process model.
- The Linux release archives are statically linked. glibc resolves hostnames
  through NSS modules loaded at run time; if those modules do not match the
  build glibc, pass a numeric address instead of a hostname.
- macOS does not support fully static executables. The macOS archives link only
  against the system libraries that every macOS installation provides, so they
  are portable across macOS versions but not self-contained in the Linux sense.

## Reading the numbers

Loopback results in this repository measure the tool and the kernel loopback
path. They are useful for regression detection and say nothing about wide-area
latency. A single connect time also includes ARP or neighbour discovery on a
cold path, DNS time is excluded because resolution happens once before sampling,
and the first sample of a run can be slower than the rest for reasons outside
the target's control.
