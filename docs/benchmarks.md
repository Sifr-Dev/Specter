# Benchmarks

Loopback only: this measures the prober's own overhead plus the kernel loopback
path, not a real network.

- **Machine:** AMD Ryzen 7 7435HS (8 cores, 16 threads), 15 GiB RAM, Linux
  7.3.6-zen1-1-zen. GCC 16.2.1, `-O2 -std=c++17`.
- **Workload:** `python3 -m http.server 8899 --bind 127.0.0.1`, HTTP/1.0 `GET /`.
- **Sample size:** 20 sequential samples with the default 2000 ms deadline.
- **Method:** one run of `./specter 127.0.0.1:8899 -n 20 --http`, times in
  milliseconds, no discarded warm up.

```text
specter 127.0.0.1:8899  ok=20/20 connected=20 first_byte_ok=20
  connect    min 0.017  p50 0.020  p90 0.026  p99 0.072  max 0.072  mean 0.024 ms
  first_byte min 0.053  p50 0.086  p90 0.118  p99 0.172  max 0.172  mean 0.088 ms
```

These numbers are dominated by process scheduling and by the Python test server,
and they say nothing about wide-area latency. Samples are sequential, so there is
no concurrency effect to measure.

To repeat it:

```sh
make
python3 -m http.server 8899 --bind 127.0.0.1 &
./specter 127.0.0.1:8899 -n 20 --http
```
