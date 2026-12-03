# Changelog

All notable changes to Specter are recorded here. The version is defined in
the `Makefile` (`VERSION`) and mirrored in `version.hpp` as a build fallback;
`specter --version` prints it. Tags are annotated and immutable.

## [0.1.1] - 2026-12-03

The first release built by CI and the first one that packages can point at:
the release workflow, the documentation set and the packaging recipes all land
after `v0.1.0`.

### Added

- `specter --version` (`-V`) prints `specter 0.1.1`. The Makefile owns the
  version and injects it as `-DSPECTER_VERSION`.
- A tag-driven release workflow (`.github/workflows/release.yml`) that runs the
  193-check harness, builds four archives (Linux x86_64 and aarch64 statically
  linked, macOS arm64 and x86_64), writes `SHA256SUMS` and attaches everything
  to the GitHub Release.
- A documentation set under `docs/`: `architecture.md`, `limits.md` and
  `verification.md`, covering the measurement path, what the tool cannot
  measure and how the checks are run.
- Packaging recipes for Debian, Fedora, openSUSE, Gentoo and Nix, pinned to
  this tag.
- This changelog.

### Changed

- The summary table fits 78 columns, so it reads without wrapping in a default
  terminal.
- Both READMEs were rewritten around a captured run: install, the command
  options, JSON output, exit codes and the honest limits of a first-byte
  prober. The Arabic README mirrors the English one.
- The source comments dropped their em dashes.

### Fixed

- Nothing user-visible beyond the documentation and packaging gaps above; the
  measurement code is unchanged from `v0.1.0`.

## [0.1.0] - 2026-12-01

Initial release: a zero-dependency C++17 TCP and HTTP first-byte latency
prober with per-sample diagnostics, percentile summaries, JSON output and a
deterministic verification harness.

[0.1.1]: https://github.com/Sifr-Dev/Specter/releases/tag/v0.1.1
[0.1.0]: https://github.com/Sifr-Dev/Specter/releases/tag/v0.1.0
