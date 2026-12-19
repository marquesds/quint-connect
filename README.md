# Quint Connect for Elixir

`quint_connect` brings model-based testing with [Quint](https://quint.sh/) to Elixir projects. It generates ITF traces with the Quint CLI, decodes each trace, and replays the actions against an Elixir driver that wraps your implementation.

This package is an Elixir sibling of the Rust [`quint-connect`](https://github.com/quint-co/quint-connect) crate. It keeps the same Apache-2.0 license and ports the core workflow into idiomatic ExUnit.

## Installation

Add `quint_connect` to `mix.exs`:

```elixir
def deps do
  [
    {:quint_connect, "~> 0.4.0", only: :test}
  ]
end
```

Install the Quint CLI separately:

```bash
npm install --global @informalsystems/quint
```

Requirements:

- Elixir 1.19+
- Erlang/OTP 28+
- Quint CLI on `PATH` (same contract as the [Rust quint-connect](https://github.com/quint-co/quint-connect); no pinned Quint version). Observation flags need Quint 0.34+. Veil flags (`--backend veil`) need Quint 0.35+.
- Java 21+ for `quint_verify` with the default Apalache backend, or with TLC.
- For Veil: run `quint veil install` once (Lean and Veil). Replay of a Veil counterexample needs a Quint CLI whose `quint verify --help` lists `--mbt`. Published `@informalsystems/quint` 0.35.0 does not include that flag yet.

From Quint 0.34 onward, `quint run` and `quint verify` check every `invariant` definition in the main module when you do not pass `--invariant`, `--invariants`, or `--no-invariant`.

`quint_connect` emits `verify --mbt` only when `quint verify --help` lists that flag. On published Quint 0.35.0, Veil checks still run; counterexample replay waits for a CLI that writes MBT metadata.

## Quick Start

Write a driver that translates each Quint action into implementation calls:

```elixir
defmodule CounterDriver do
  @behaviour QuintConnect.Driver
  @behaviour QuintConnect.State

  import QuintConnect.Step.Switch

  def init(_opts), do: {:ok, %{"counter" => nil}}

  def step(state, step) do
    quint_switch step do
      init -> {:ok, %{"counter" => 0}}
      inc(amount) -> {:ok, Map.update!(state, "counter", &(&1 + amount))}
    end
  end

  def from_implementation(state), do: {:ok, state}
end
```

For Quint action names that are not valid Elixir identifiers, use string clauses:

```elixir
quint_switch step do
  "MoveX", [corner?, coordinate?] -> move_x(corner? || coordinate?)
  "MoveO", [coordinate] -> move_o(coordinate)
end
```

Required picks return `{:error, {:missing_nondet, name}}` when absent. Optional
picks end in `?` and bind `nil` when absent.

Use the ExUnit DSL to generate Quint traces and replay them:

```elixir
defmodule CounterMBTTest do
  use QuintConnect.Case, spec: "priv/examples/counter.qnt"

  quint_run "counter follows the model",
    driver: CounterDriver,
    max_samples: 10,
    max_steps: 20,
    seed: "1"
end
```

For Quint `test` actions:

```elixir
quint_test "counter property",
  driver: CounterDriver,
  test: "counterWorks",
  max_samples: 10,
  seed: "1"
```

For formal verification:

```elixir
quint_verify "counter invariant",
  invariant: "counter >= 0",
  max_steps: 10
```

Veil model checking needs a finite reachable state space, or `:state_constraints`. `priv/examples/veil_mbt.qnt` keeps `n` in `0..3`. `belowFour` holds. `belowThree` fails and, when the CLI wrote MBT metadata, the driver can replay the counterexample before the test fails:

```elixir
defmodule VeilMbtDriver do
  @behaviour QuintConnect.Driver
  alias QuintConnect.Step

  def init(_opts), do: {:ok, %{"n" => nil}}
  def step(_impl, %Step{action_taken: "init"}), do: {:ok, %{"n" => 0}}
  def step(impl, %Step{action_taken: "step"}), do: {:ok, %{"n" => rem(impl["n"] + 1, 4)}}
end

defmodule VeilMbtTest do
  use QuintConnect.Case, spec: "priv/examples/veil_mbt.qnt"

  quint_verify "finite counter stays below four",
    backend: "veil",
    invariant: "belowFour",
    max_steps: 5

  quint_verify "replay veil counterexample",
    driver: VeilMbtDriver,
    backend: "veil",
    mbt: true,
    invariant: "belowThree",
    max_steps: 5
end
```

Prepare Veil before first use:

```elixir
{:ok, _} = QuintConnect.Veil.install()
{:ok, _} = QuintConnect.Veil.status()
```

## Driver Contract

The driver `init` callback creates the implementation state. `step/2` receives a `QuintConnect.Step` with:

- `action_taken`: the Quint action name.
- `nondet_picks`: decoded nondeterministic choices.
- `state`: the comparable model state after metadata is removed and `state_path` is applied.

If the driver also implements the state projection callback, replay compares the projected implementation state after every step.

## Configuration

Common options:

| Option | Purpose |
| --- | --- |
| `:seed` | Reproduce Quint traces. |
| `:max_samples` | Number of generated traces. |
| `:max_steps` | Maximum steps for `quint run` or `quint verify`. |
| `:n_traces` | Number of generated traces when `:max_samples` is absent. |
| `:main_module` | Quint module passed as `--main`. |
| `:init_action` | Init action name for `quint run`; defaults to `"init"`. |
| `:step_action` | Step action name for `quint run`; defaults to `"step"`. |
| `:backend` | Quint backend for `run`, `test`, and `verify`. |
| `:n_threads` | Threads for the Quint Rust backend. |
| `:invariant` | Single invariant expression/name for `quint run` or `verify`. |
| `:invariants` | Invariant names for `quint run --invariants` or `verify --invariants`. |
| `:temporal`, `:inductive_invariant` | Temporal and inductive properties for `quint verify`. |
| `:random_transitions`, `:apalache_config`, `:tlc_config`, `:apalache_version`, `:server_endpoint` | Advanced `quint verify` options. |
| `:observations` | Observation names/expressions for `quint run` or `quint verify --observation`. |
| `:no_invariant` | Skips declared invariants (`quint run` / `quint verify`). |
| `:search_observations` | Search observation definitions after invariants hold (`quint verify`). |
| `:state_constraints` | Veil state constraint definition names. |
| `:proofs`, `:trust_smt`, `:synthesize_invariant`, `:symbolic` | Veil verification modes (`quint verify --backend veil`). |
| `:witnesses` | Deprecated Quint `run --witnesses`; prefer observation definitions. |
| `:hide` | Variable names hidden from terminal output. |
| `:mbt` | Enables `quint run --mbt` (default `true`). On `verify`, emitted only with `backend: "veil"`, and only useful when that CLI lists `verify --mbt`. |
| `:write_itf` | Force `quint verify --out-itf` (defaults to `true` when `quint_verify` passes a `driver`). |
| `:state_path` | Path into model state before comparison. |
| `:nondet_path` | Path to a custom action record when not using `--mbt`. |
| `:quint_executable` | CLI executable; defaults to `"quint"`. |
| `:verbosity` | Quint verbosity; defaults to `0` for subprocess runs. |

Environment variables:

| Variable | Purpose |
| --- | --- |
| `QUINT_VERBOSE` | Default verbosity passed to Quint. |
| `QUINT_SEED` | Default seed when no `:seed` option is provided. |
| `QUINT_VEIL_CHECKERS` | Veil compiled checker cache size (`quint verify --backend veil`). |

When neither `:seed` nor `QUINT_SEED` is set, `Runner` generates a seed and
passes it to Quint. Replay failures include `QUINT_SEED=...` reproduction text.

## Examples

The `priv/examples/` directory includes:

- `counter.qnt` — minimal MBT flow.
- `counter_props.qnt` — counter with `invariant nonNegative` and `observation reachedTwo`.
- `veil_mbt.qnt` — finite counter for Veil (`belowFour` holds, `belowThree` fails).
- `tictactoe.qnt` — Rust upstream-style game model using optional picks.
- `two_phase_commit.qnt` — compact protocol model with custom `nondet_path`.

## Local Development

Run the normal suite:

```bash
mix test
```

Run tests that require the Quint CLI:

```bash
mix test --include quint
```

The `:quint` suite includes self-hosted specs under `priv/specs/`. These specs replay through `QuintConnect.Case` and validate the package's own CLI and step extraction behavior.

Release checks:

```bash
mix format --check-formatted
mix test --include quint
mix docs
mix hex.build
```

## Limitations

- ITF decoding covers the value shapes emitted by current Quint traces: bigint, map, set, tuple, records, and variants.
- State comparison is exact. Drivers should project implementation state into the same shape as the Quint model.
- The package shells out to the Quint CLI; it does not embed Quint.
- Veil explores every reachable state. An unbounded `int` with no `:state_constraints` does not terminate.
- Verify replay runs only when the ITF contains `mbt::actionTaken`. Apalache and TLC traces skip replay.

## License

Apache-2.0. See [LICENSE](LICENSE).
