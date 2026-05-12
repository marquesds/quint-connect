defmodule QuintConnect.SelfSpecTest.CLIDriver do
  @behaviour QuintConnect.Driver
  @behaviour QuintConnect.State

  alias QuintConnect.{Config, QuintCLI, Step}

  @initial %{
    "command" => "init",
    "specPath" => "",
    "seedValue" => "",
    "maxSamples" => 0,
    "nTraces" => 0,
    "outItf" => "",
    "hasMbt" => false,
    "verbosity" => "",
    "initAction" => "",
    "stepAction" => "",
    "maxSteps" => 0,
    "matchPattern" => "",
    "argCount" => 0
  }

  @flag_fields [
    {"seedValue", "--seed", :string},
    {"maxSamples", "--max-samples", :int},
    {"nTraces", "--n-traces", :int},
    {"outItf", "--out-itf", :string},
    {"verbosity", "--verbosity", :string},
    {"initAction", "--init", :string},
    {"stepAction", "--step", :string},
    {"maxSteps", "--max-steps", :int},
    {"matchPattern", "--match", :string}
  ]

  def init(_opts), do: {:ok, initial()}
  def step(_impl, %Step{action_taken: "init"}), do: {:ok, initial()}

  def step(_impl, %Step{action_taken: "RunArgv"}) do
    config = %Config{seed: "1", max_samples: 3, max_steps: 7}
    {:ok, summarize(QuintCLI.argv("spec.qnt", "run_{seq}.itf.json", config, mode: :run))}
  end

  def step(_impl, %Step{action_taken: "TestArgv"}) do
    config = %Config{seed: "1", max_samples: 2, test_name: "happy"}
    {:ok, summarize(QuintCLI.argv("spec.qnt", "test_{seq}.itf.json", config, mode: :test))}
  end

  def from_implementation(impl), do: {:ok, impl}

  defp initial, do: @initial

  defp summarize(argv) do
    %{"command" => Enum.at(argv, 0), "specPath" => Enum.at(argv, 1)}
    |> Map.merge(flag_summary(argv))
    |> Map.put("hasMbt", "--mbt" in argv)
    |> Map.put("argCount", length(argv))
  end

  defp flag_summary(argv), do: Map.new(@flag_fields, &flag_value(argv, &1))
  defp flag_value(argv, {name, flag, :int}), do: {name, int_after(argv, flag)}
  defp flag_value(argv, {name, flag, :string}), do: {name, value_after(argv, flag)}
  defp int_after(argv, flag), do: argv |> value_after(flag) |> parse_int()
  defp parse_int(""), do: 0
  defp parse_int(value), do: String.to_integer(value)

  defp value_after(argv, flag) do
    case Enum.find_index(argv, &(&1 == flag)) do
      nil -> ""
      index -> Enum.at(argv, index + 1, "")
    end
  end
end

defmodule QuintConnect.SelfSpecTest.StepDriver do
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

  def init(_opts), do: {:ok, initial()}
  def step(_impl, %Step{action_taken: "init"}), do: {:ok, initial()}

  def step(_impl, %Step{action_taken: "ValidateStepExtraction"}) do
    with {:ok, mbt} <- Step.from_state(mbt_state(), %Config{state_path: ["model"]}),
         {:ok, custom} <- Step.from_state(custom_state(), custom_config()) do
      {:ok, summarize(mbt, custom)}
    end
  end

  def from_implementation(impl), do: {:ok, impl}

  defp initial, do: @initial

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

defmodule QuintConnect.SelfSpecTest do
  use QuintConnect.Case, spec: "priv/specs/quint_connect_cli.qnt"

  @tag :quint
  quint_run("self-validates run argv",
    driver: QuintConnect.SelfSpecTest.CLIDriver,
    step_action: "RunArgv",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )

  @tag :quint
  quint_run("self-validates test argv",
    driver: QuintConnect.SelfSpecTest.CLIDriver,
    step_action: "TestArgv",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )
end

defmodule QuintConnect.SelfSpecStepTest do
  use QuintConnect.Case, spec: "priv/specs/quint_connect_step.qnt"

  @tag :quint
  quint_run("self-validates step extraction",
    driver: QuintConnect.SelfSpecTest.StepDriver,
    step_action: "ValidateStepExtraction",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )
end
