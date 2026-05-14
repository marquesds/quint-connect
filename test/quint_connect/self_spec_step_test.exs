defmodule QuintConnect.SelfSpecStepTest.Driver do
  @behaviour QuintConnect.Driver
  @behaviour QuintConnect.State

  alias QuintConnect.{Config, Step}

  @initial %{
    "mbtAction" => "init",
    "mbtPick" => 0,
    "customAction" => "none",
    "customPick" => 0,
    "comparable" => 0
  }

  def init(_opts), do: {:ok, @initial}
  def step(_impl, %Step{action_taken: "init"}), do: {:ok, @initial}

  def step(_impl, %Step{action_taken: "ValidateStepExtraction"}) do
    with {:ok, mbt} <- Step.from_state(mbt_state(), %Config{state_path: ["model"]}),
         {:ok, custom} <- Step.from_state(custom_state(), custom_config()) do
      {:ok, summarize(mbt, custom)}
    end
  end

  def from_implementation(impl), do: {:ok, impl}

  defp mbt_state do
    %{
      "mbt::actionTaken" => "DoWork",
      "mbt::nondetPicks" => %{"amount" => %{"tag" => "Some", "value" => 7}},
      "model" => 42
    }
  end

  defp custom_state do
    %{
      "chosen" => %{"tag" => "CustomWork", "value" => %{"choice" => 9}},
      "payload" => %{"model" => 42}
    }
  end

  defp custom_config, do: %Config{nondet_path: ["chosen"], state_path: ["payload", "model"]}

  defp summarize(mbt, custom) do
    %{
      "mbtAction" => mbt.action_taken,
      "mbtPick" => mbt.nondet_picks["amount"],
      "customAction" => custom.action_taken,
      "customPick" => custom.nondet_picks["choice"],
      "comparable" => mbt.state
    }
  end
end

defmodule QuintConnect.SelfSpecStepTest do
  use QuintConnect.Case, spec: "priv/specs/quint_connect_step.qnt"

  @tag :quint
  quint_run("self-validates step extraction",
    driver: QuintConnect.SelfSpecStepTest.Driver,
    step_action: "ValidateStepExtraction",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )
end
