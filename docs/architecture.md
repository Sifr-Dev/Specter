# Architecture

| File | Responsibility |
|---|---|
| `main.cpp` | CLI parsing, non-blocking connect/send/receive loop, output formatting |
| `probe.hpp` | Pure target parsing, JSON escaping, HTTP request framing, failure classification |
| `stats.hpp` | Percentile summary over a sample vector |
| `tests/verify.cpp` | Deterministic assertions plus loopback fixture-server diagnostics |

The network path uses `O_NONBLOCK` sockets, `poll`-style waits and an absolute
deadline per sample, so a connect, a send and a receive share one budget instead
of each getting a fresh one. Interrupted waits do not consume a separate budget
either.

The pure parsing and classification logic lives in `probe.hpp`, which is why the
harness can test target parsing, JSON escaping and every failure cause without
opening a socket. Only the four diagnostics cases in `tests/verify.cpp` fork a
fixture server, and they exercise the real binary against real kernel behaviour.

`stats.hpp` computes percentiles with the nearest-order-statistic rule
`round(q · (n − 1))`, so no interpolation is invented between samples.
