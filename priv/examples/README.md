# Examples

This directory contains small Quint specifications used by integration tests and documentation examples.

`counter.qnt` is intentionally minimal: it initializes a counter and increments it by one through a nondeterministic pick. The integration test runs it through the real Quint CLI when `quint` is installed.

`counter_props.qnt` adds named properties `nonNegative` and `reachedTwo` for `--invariant` and `--observation`.

`veil_mbt.qnt` is a finite counter (`n` stays in `0..3`) for Veil. `belowFour` holds. `belowThree` fails, which is the README replay example.

`tictactoe.qnt` mirrors the upstream Rust example shape and exercises optional nondeterministic picks through the `quint_switch` DSL.

`two_phase_commit.qnt` is a compact protocol model that records actions in a custom sum type, then replays with `state_path` and `nondet_path`.
