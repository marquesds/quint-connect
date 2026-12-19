# Changelog

All notable changes to this project will be documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- Document Quint version, Java, and Veil `--mbt` requirements, and add a finite Veil example spec.
- Emit `quint verify --mbt` only when the installed CLI lists that flag.
- Detect Quint CLI flags as whole help tokens, so `--invariant` does not match `--invariants`.

## [0.4.0] - 2026-12-19

### Added

- Quint `run` flags: `--observation`, `--no-invariant`.
- Quint `verify` flags for observations, Veil (`--backend veil`), `--state-constraints`, `--proofs`, `--trust-smt`, `--synthesize-invariant`, `--symbolic`, and `--out-itf`.
- Veil setup helpers: `QuintConnect.Veil.status/1`, `QuintConnect.Veil.install/1`.
- Optional verify trace replay when a `driver:` is given and ITF includes MBT metadata.
- `QuintConnect.QuintCLI.Capabilities` for feature detection from `quint <mode> --help`.
- Self-hosted Quint specs for verify argv, config validation, and verify replay.

### Changed

- `quint_verify` requests `--out-itf` when a driver replays counterexample or observation traces.
- `quint_test` now passes the `:test` option to `quint test --match` instead of the ExUnit test title. Quint 0.34+ exits with an error when `--match` selects no definitions.

### Deprecated

- Documented Quint `--witnesses` as deprecated in favor of observation definitions.

## [0.3.0] - 2026-12-19

### Added

- `quint_verify` ExUnit DSL for `quint verify` invariant and temporal checks.
- CLI/config support for Quint `verify` flags available in 0.32.

### Changed

- Updated Hex patch dependencies.

## [0.2.0] - 2026-05-14

### Added

- CLI parity for current Quint `run` and `test` flags.
- Generated/effective seed tracking with replay reproduction messages.
- `QuintConnect.Step.Switch.quint_switch/2` for action dispatch and nondet binding.
- Tictactoe and compact two-phase commit Quint examples.

### Changed

- Replay mismatch errors now include trace, step, seed, and pretty state details.

## [0.1.0] - 2026-05-12

### Added

- Initial Elixir package for replaying Quint ITF traces through ExUnit.
- Quint CLI runner for `quint run` and `quint test`.
- ITF trace and value decoding.
- Driver, state projection, step helper, replay, and ExUnit DSL APIs.
- Self-hosted Quint specs that validate package behavior through its own DSL.
- Apache-2.0 license and open-source project documentation.
