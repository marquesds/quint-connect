defmodule QuintConnect.StepReplayTest do
  use ExUnit.Case, async: true

  alias QuintConnect.{Config, ITF.Trace, Replay, Step}

  defmodule CounterDriver do
    @behaviour QuintConnect.Driver
    @behaviour QuintConnect.State

    def init(_opts), do: {:ok, %{"counter" => nil}}

    def step(_impl, %Step{action_taken: "init"}), do: {:ok, %{"counter" => 0}}

    def step(impl, %Step{action_taken: "inc"} = step) do
      with {:ok, amount} <- Step.nondet(step, :amount) do
        {:ok, Map.update!(impl, "counter", &(&1 + amount))}
      end
    end

    def from_implementation(impl), do: {:ok, impl}
  end

  defmodule MismatchDriver do
    @behaviour QuintConnect.Driver
    @behaviour QuintConnect.State

    def step(impl, _step), do: {:ok, impl || %{"counter" => -1}}
    def from_implementation(impl), do: {:ok, impl}
  end

  test "extracts action, picks, and comparable state" do
    state = %{"mbt::actionTaken" => "inc", "mbt::nondetPicks" => %{"x" => 1}, "counter" => 2}

    assert {:ok, step} = Step.from_state(state, Config.default())
    assert step.action_taken == "inc"
    assert {:ok, 1} = Step.nondet(step, "x")
    assert step.state == %{"counter" => 2}
  end

  test "extracts custom action record" do
    config = %Config{nondet_path: ["chosen"], state_path: ["model"]}
    state = %{"chosen" => %{"tag" => "inc", "value" => %{"amount" => 2}}, "model" => 3}

    assert {:ok, step} = Step.from_state(state, config)
    assert step.action_taken == "inc"
    assert step.state == 3
  end

  test "replays a trace and compares implementation state" do
    assert :ok = Replay.run(CounterDriver, trace())
  end

  test "returns rich mismatch error" do
    assert {:error, error} = Replay.run(MismatchDriver, trace(), seed: "0xabc", trace_index: 2)
    assert error.reason == :state_mismatch
    assert error.seed == "0xabc"
    assert error.trace_index == 2
    assert error.step_index == 0
    assert Exception.message(error) =~ "Reproduce this error with `QUINT_SEED=0xabc`"
    assert Exception.message(error) =~ "specification"
    assert Exception.message(error) =~ "implementation"
  end

  defp trace do
    "test/fixtures/traces/counter.itf.json"
    |> Trace.from_file()
    |> elem(1)
  end
end
