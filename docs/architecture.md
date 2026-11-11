# Architecture

**English** | [العربية](ar/architecture.md)

Specter is four files and one dependency-free link step.

| File | Responsibility |
|---|---|
| `main.cpp` | CLI parsing, the non-blocking connect/send/receive path, per-sample accounting, output formatting |
| `probe.hpp` | Pure target parsing, JSON escaping, HTTP request framing, failure classification and rendering |
| `stats.hpp` | Nearest-rank percentile summary over a sample vector |
| `tests/verify.cpp` | Deterministic assertions, plus loopback fixture-server diagnostics against the real binary |

`probe.hpp` and `stats.hpp` contain no sockets and no clock calls. That is what
lets the harness test parsing and classification exhaustively without touching
the network. `main.cpp` owns every syscall.

## A run

1. Parse `host:port` into a host and a port. A bare host is rejected before any
   lookup, and a literal IPv6 address must be bracketed so the port separator is
   unambiguous.
2. Resolve the host once with `getaddrinfo`, asking for `SOCK_STREAM` on any
   address family. The full address list is kept for the run.
3. Take `count` samples sequentially. Each sample tries the address list in
   order and stops at the first address whose connect completes. The next
   address is tried only when connect fails, so a working first address does not
   fall through to a second one.
4. Summarize the connect times, and the first-byte times when `--http` is set,
   then print one table or one JSON object.

Samples never overlap. There is one socket at a time, which is why the tool
measures latency and not capacity.

## Timing

Each sample has one absolute deadline, `now + timeout`. The socket is switched
to `O_NONBLOCK`; `connect()` either completes, fails immediately, or returns
`EINPROGRESS`; a `select()` loop waits for writability and then reads
`SO_ERROR` to learn whether the kernel completed or rejected the connection.

`wait_for` computes the remaining time from the same deadline on every call. A
wait interrupted by a signal is retried without being charged a new budget. A
spurious readiness that produces `EAGAIN` returns to the wait, which re-checks
the deadline. Connect, request send and first-byte receive therefore share one
budget: `-t 2000` bounds the whole sample at two seconds, not each phase at two
seconds.

The connect timer starts immediately before `connect()` and stops when
`SO_ERROR` reports success. The first-byte timer starts at that point and stops
when the first byte arrives, so it includes the time to send the request. Both
are wall-clock differences around syscalls.

## How a sample is classified

A failed sample carries the phase it failed in (`Connect`, `Send`, `FirstByte`)
and a cause. The cause comes from the event that actually ended the sample:
an errno, a zero-length read, or an expired deadline. A missing error is never
turned into a timeout, and a zero errno is never treated as one.

| Phase | Event | Cause | Diagnostic |
|---|---|---|---|
| Connect | `ECONNREFUSED` | refused | `connection refused` |
| Connect | `ENETUNREACH` | network unreachable | `network unreachable` |
| Connect | `EHOSTUNREACH` | host unreachable | `host unreachable` |
| Connect | `ECONNRESET` or `EPIPE` | reset | `connection reset while connecting` |
| Connect | deadline expired in `wait_for` | timeout | `connect timed out after N ms` |
| Connect | any other errno | other | `connect failed: <strerror>` |
| Send | deadline expired | timeout | `request send timed out after N ms` |
| Send | `ECONNRESET` or `EPIPE` | reset | `connection reset by peer before first byte` |
| Send | any other errno | other | `request send failed: <strerror>` |
| First byte | `recv()` returns a byte | success | no diagnostic |
| First byte | `recv()` returns 0 | peer close | `connection closed by peer before first byte` |
| First byte | `ECONNRESET`, `EPIPE` | reset | `connection reset by peer before first byte` |
| First byte | deadline expired | timeout | `first byte timed out after N ms` |
| First byte | any other errno | other | `first byte failed: <strerror>` |

The two rules that matter:

- **Timeout means the deadline expired.** Only `wait_for` returning `TimedOut`
  sets `FailureCause::TimedOut`. `errno == 0` after a failed connect is not a
  timeout; it means the kernel reported no error where the code expected one,
  and it is handled as `None` or `Other` explicitly.
- **A clean close is an answer.** `recv() == 0` before the first byte is the peer
  ending the connection. Reporting it as a timeout would blame the target's
  deadline for the target's own decision.

For a plain TCP run, a sample succeeds when connect completes. For `--http`, a
sample succeeds only when a byte arrives, so a TCP connection that is closed or
goes silent before the response is counted as a failure even though the connect
succeeded.

## Percentiles and output

`stats.hpp` sorts a copy of the samples and selects each percentile at
`round(q * (n - 1))`, the nearest order statistic. No value is interpolated
between samples, and a single sample returns the same value for every
percentile. An empty vector returns zeros, which is what the summary shows when
every sample failed.

The table prints one row per phase, two spaces of indent, then `min`, `p50`,
`p90`, `p99`, `max` and `mean` with three decimals. Each row is 78 columns wide
so it fits an 80-column terminal with room for the prompt. JSON carries the same
fields as numbers, with the failure counts and target alongside them.
