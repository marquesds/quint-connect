defmodule QuintConnect.SelfSpecVerifyTest.VerifyCLIDriver do
  @behaviour QuintConnect.Driver
  @behaviour QuintConnect.State

  alias QuintConnect.{Config, QuintCLI, Step}

  @initial %{
    "command" => "init",
    "backendValue" => "",
    "invariantValue" => "",
    "hasNoInvariant" => false,
    "observationValue" => "",
    "searchObservations" => false,
    "stateConstraintsValue" => "",
    "proofsPath" => "",
    "trustSmt" => false,
    "synthesizeInvariant" => "",
    "symbolic" => false,
    "hasMbt" => false,
    "outItf" => "",
    "argCount" => 0
  }

  def init(_opts), do: {:ok, @initial}
  def step(_impl, %Step{action_taken: "init"}), do: {:ok, @initial}

  def step(_impl, %Step{action_taken: action}) do
    case argv_for(action) do
      {:ok, argv} -> {:ok, summarize(argv)}
      :error -> {:error, {:unimplemented_action, action}}
    end
  end

  def from_implementation(impl), do: {:ok, impl}

  defp argv_for(action) when action in ["VerifyVeilArgv", "VerifyVeilNoMbtArgv"] do
    config = %Config{
      backend: "veil",
      invariant: "safe",
      observations: ["seen"],
      state_constraints: ["StateOK"],
      mbt: true
    }

    {:ok, QuintCLI.argv("spec.qnt", "verify.itf.json", config, mode: :verify)}
  end

  defp argv_for("VerifySearchObservationsArgv") do
    config = %Config{backend: "veil", search_observations: true, mbt: false}
    {:ok, QuintCLI.argv("spec.qnt", nil, config, mode: :verify)}
  end

  defp argv_for("VerifyNoInvariantArgv") do
    config = %Config{no_invariant: true, mbt: false}
    {:ok, QuintCLI.argv("spec.qnt", nil, config, mode: :verify)}
  end

  defp argv_for("VerifyProofsArgv") do
    config = %Config{backend: "veil", proofs: "proofs.lean", trust_smt: true, mbt: false}
    {:ok, QuintCLI.argv("spec.qnt", nil, config, mode: :verify)}
  end

  defp argv_for("VerifySynthesizeArgv") do
    config = %Config{backend: "veil", synthesize_invariant: "Inv", mbt: false}
    {:ok, QuintCLI.argv("spec.qnt", nil, config, mode: :verify)}
  end

  defp argv_for("VerifySymbolicArgv") do
    config = %Config{backend: "veil", symbolic: true, mbt: false}
    {:ok, QuintCLI.argv("spec.qnt", nil, config, mode: :verify)}
  end

  defp argv_for("VerifyApalacheNoMbtArgv") do
    config = %Config{backend: "apalache", invariant: "safe", mbt: true}
    {:ok, QuintCLI.argv("spec.qnt", nil, config, mode: :verify)}
  end

  defp argv_for(_action), do: :error

  defp summarize(argv) do
    %{
      "command" => Enum.at(argv, 0),
      "backendValue" => value_after(argv, "--backend"),
      "invariantValue" => value_after(argv, "--invariant"),
      "hasNoInvariant" => "--no-invariant" in argv,
      "observationValue" => value_after(argv, "--observation"),
      "searchObservations" => "--search-observations" in argv,
      "stateConstraintsValue" => values_after(argv, "--state-constraints") |> Enum.join(","),
      "proofsPath" => value_after(argv, "--proofs"),
      "trustSmt" => "--trust-smt" in argv,
      "synthesizeInvariant" => value_after(argv, "--synthesize-invariant"),
      "symbolic" => "--symbolic" in argv,
      "hasMbt" => "--mbt" in argv,
      "outItf" => value_after(argv, "--out-itf"),
      "argCount" => length(argv)
    }
  end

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

defmodule QuintConnect.SelfSpecVerifyTest do
  use QuintConnect.Case, spec: "priv/specs/quint_connect_verify_cli.qnt"

  @driver QuintConnect.SelfSpecVerifyTest.VerifyCLIDriver

  @tag :quint
  test "self-validates veil verify argv" do
    assert :ok = QuintConnect.Case.run_quint(:run, veil_argv_opts())
  end

  defp veil_argv_opts do
    [
      spec: quint_connect_spec(),
      driver: @driver,
      step_action: veil_argv_action(),
      max_steps: 1,
      max_samples: 1,
      seed: "1"
    ]
  end

  defp veil_argv_action do
    if QuintConnect.QuintCLI.Capabilities.flag?("quint", :verify, "--mbt"),
      do: "VerifyVeilArgv",
      else: "VerifyVeilNoMbtArgv"
  end

  @tag :quint
  quint_run("self-validates search-observations argv",
    driver: @driver,
    step_action: "VerifySearchObservationsArgv",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )

  @tag :quint
  quint_run("self-validates no-invariant argv",
    driver: @driver,
    step_action: "VerifyNoInvariantArgv",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )

  @tag :quint
  quint_run("self-validates proofs argv",
    driver: @driver,
    step_action: "VerifyProofsArgv",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )

  @tag :quint
  quint_run("self-validates synthesize argv",
    driver: @driver,
    step_action: "VerifySynthesizeArgv",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )

  @tag :quint
  quint_run("self-validates symbolic argv",
    driver: @driver,
    step_action: "VerifySymbolicArgv",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )

  @tag :quint
  quint_run("self-validates apalache verify omits mbt",
    driver: @driver,
    step_action: "VerifyApalacheNoMbtArgv",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )
end
