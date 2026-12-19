defmodule QuintConnect.Examples.CounterPropsDriver do
  @behaviour QuintConnect.Driver
  @behaviour QuintConnect.State

  alias QuintConnect.Step

  def init(_opts), do: {:ok, %{"counter" => nil}}
  def step(_impl, %Step{action_taken: "init"}), do: {:ok, %{"counter" => 0}}

  def step(impl, %Step{action_taken: action} = step) when action in ["inc", "step"] do
    {:ok, amount} = Step.nondet(step, :amount)
    {:ok, Map.update!(impl, "counter", &(&1 + amount))}
  end

  def from_implementation(impl), do: {:ok, impl}
end

defmodule QuintConnect.Examples.CounterPropsTest do
  use QuintConnect.Case, spec: "priv/examples/counter_props.qnt"

  @tag :quint
  quint_run("counter_props follows the model",
    driver: QuintConnect.Examples.CounterPropsDriver,
    invariant: "nonNegative",
    max_samples: 5,
    max_steps: 5,
    seed: "1"
  )

  @tag :quint
  test "counter_props can target an observation" do
    if QuintConnect.QuintCLI.Capabilities.flag?("quint", :run, "--observation") do
      opts = [
        spec: quint_connect_spec(),
        driver: QuintConnect.Examples.CounterPropsDriver,
        observations: ["reachedTwo"],
        max_samples: 20,
        max_steps: 5,
        seed: "1"
      ]

      assert :ok = QuintConnect.Case.run_quint(:run, opts)
    end
  end
end
