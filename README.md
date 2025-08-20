<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset=".github/banner-dark.svg">
    <img alt="sifr-probe — built from zero" src=".github/banner-light.svg" width="100%">
  </picture>
</p>

# sifrprobe

zero-dependency TCP latency prober in ~150 lines of C++17. connect RTT and HTTP
first-byte timing with min/p50/p90/p99/max/mean, human or `--json` output.
links nothing. posix sockets only.

## usage

```sh
sifrprobe example.com:80 -n 20 --http
sifrprobe 127.0.0.1:8899 --http --json | jq .first_byte.p99
```

## evidence (this machine, 2025-01-06)