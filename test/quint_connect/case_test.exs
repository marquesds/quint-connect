defmodule QuintConnect.CaseTest.Driver do
  @behaviour QuintConnect.Driver
  @behaviour QuintConnect.State

  alias QuintConnect.Step

  def init(_opts), do: {:ok, %{"counter" => nil}}
  def step(_impl, %Step{action_taken: "init"}), do: {:ok, %{"counter" => 0}}

  def step(impl, %Step{action_taken: "inc"} = step) do
    {:ok, amount} = Step.nondet(step, :amount)
    {:ok, Map.update!(impl, "counter", &(&1 + amount))}
  end

  def from_implementation(impl), do: {:ok, impl}
end

defmodule QuintConnect.CaseTest.MismatchDriver do
  @behaviour QuintConnect.Driver
  @behaviour QuintConnect.State

  def step(impl, _step), do: {:ok, impl || %{"counter" => -1}}
  def from_implementation(impl), do: {:ok, impl}
end

defmodule QuintConnect.CaseTest do
  use QuintConnect.Case, spec: "priv/examples/counter.qnt"

  @trace_paths ["test/fixtures/traces/counter.itf.json"]

  test "exposes spec path" do
    assert quint_connect_spec() == "priv/examples/counter.qnt"
  end

  quint_run("replays generated run fixture",
    driver: QuintConnect.CaseTest.Driver,
    trace_paths: @trace_paths
  )

  quint_test("replays generated test fixture",
    driver: QuintConnect.CaseTest.Driver,
    test: "counterWorks",
    trace_paths: @trace_paths
  )

  quint_verify("runs verify through DSL",
    config: %QuintConnect.Config{quint_executable: "/usr/bin/true"}
  )

  @tag :quint
  quint_verify("verifies counter invariant",
    invariant: "counter >= 0",
    max_steps: 1,
    server_endpoint: "localhost:18823",
    verbosity: 0
  )

  test "adds seed and trace index to replay errors" do
    opts = [
      driver: QuintConnect.CaseTest.MismatchDriver,
      trace_paths: @trace_paths,
      seed: "0xabc"
    ]

    assert {:error, error} = QuintConnect.Case.run_quint(:run, opts)
    assert error.seed == "0xabc"
    assert error.trace_index == 1
  end
end
