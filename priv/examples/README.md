# Examples

This directory contains small Quint specifications used by integration tests and documentation examples.

`counter.qnt` is intentionally minimal: it initializes a counter and increments it by one through a nondeterministic pick. The integration test runs it through the real Quint CLI when `quint` is installed.

`tictactoe.qnt` mirrors the upstream Rust example shape and exercises optional nondeterministic picks through the `quint_switch` DSL.

`two_phase_commit.qnt` is a compact protocol model that records actions in a custom sum type, then replays with `state_path` and `nondet_path`.
