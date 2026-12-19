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
    "backendValue" => "",
    "nThreads" => 0,
    "invariantValue" => "",
    "invariantsValue" => "",
    "witnessesValue" => "",
    "hideValue" => "",
    "hasNoInvariant" => false,
    "observationValue" => "",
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
    {"matchPattern", "--match", :string},
    {"backendValue", "--backend", :string},
    {"nThreads", "--n-threads", :int},
    {"invariantValue", "--invariant", :string},
    {"invariantsValue", "--invariants", :list},
    {"witnessesValue", "--witnesses", :list},
    {"hideValue", "--hide", :list}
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

  def step(_impl, %Step{action_taken: "RunAdvancedArgv"}) do
    config = %Config{
      seed: "1",
      max_samples: 3,
      backend: "typescript",
      n_threads: 4,
      invariant: "safe",
      invariants: ["A", "B"],
      witnesses: ["W"],
      hide: ["secret", "tmp"]
    }

    {:ok, summarize(QuintCLI.argv("spec.qnt", "run_{seq}.itf.json", config, mode: :run))}
  end

  def step(_impl, %Step{action_taken: "TestBackendArgv"}) do
    config = %Config{seed: "1", max_samples: 2, test_name: "happy", backend: "typescript"}
    {:ok, summarize(QuintCLI.argv("spec.qnt", "test_{seq}.itf.json", config, mode: :test))}
  end

  def step(_impl, %Step{action_taken: "RunObservationArgv"}) do
    config = %Config{
      seed: "1",
      max_samples: 2,
      no_invariant: true,
      observations: ["aliceRich"]
    }

    {:ok, summarize(QuintCLI.argv("spec.qnt", "run_{seq}.itf.json", config, mode: :run))}
  end

  def from_implementation(impl), do: {:ok, impl}

  defp initial, do: @initial

  defp summarize(argv) do
    %{"command" => Enum.at(argv, 0), "specPath" => Enum.at(argv, 1)}
    |> Map.merge(flag_summary(argv))
    |> Map.put("hasMbt", "--mbt" in argv)
    |> Map.put("hasNoInvariant", "--no-invariant" in argv)
    |> Map.put("observationValue", value_after(argv, "--observation"))
    |> Map.put("argCount", length(argv))
  end

  defp flag_summary(argv), do: Map.new(@flag_fields, &flag_value(argv, &1))
  defp flag_value(argv, {name, flag, :int}), do: {name, int_after(argv, flag)}
  defp flag_value(argv, {name, flag, :string}), do: {name, value_after(argv, flag)}

  defp flag_value(argv, {name, flag, :list}),
    do: {name, argv |> values_after(flag) |> Enum.join(",")}

  defp int_after(argv, flag), do: argv |> value_after(flag) |> parse_int()
  defp parse_int(""), do: 0
  defp parse_int(value), do: String.to_integer(value)

  defp value_after(argv, flag) do
    case Enum.find_index(argv, &(&1 == flag)) do
      nil -> ""
      index -> Enum.at(argv, index + 1, "")
    end
  end

  defp values_after(argv, flag) do
    case Enum.find_index(argv, &(&1 == flag)) do
      nil -> []
      index -> argv |> Enum.drop(index + 1) |> Enum.take_while(&not_flag?/1)
    end
  end

  defp not_flag?(value), do: not String.starts_with?(value, "--")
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

  @tag :quint
  quint_run("self-validates advanced run argv",
    driver: QuintConnect.SelfSpecTest.CLIDriver,
    step_action: "RunAdvancedArgv",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )

  @tag :quint
  quint_run("self-validates test backend argv",
    driver: QuintConnect.SelfSpecTest.CLIDriver,
    step_action: "TestBackendArgv",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )

  @tag :quint
  quint_run("self-validates observation argv",
    driver: QuintConnect.SelfSpecTest.CLIDriver,
    step_action: "RunObservationArgv",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )
end
