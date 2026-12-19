defmodule QuintConnect.SelfSpecValidationTest.Driver do
  @behaviour QuintConnect.Driver
  @behaviour QuintConnect.State

  alias QuintConnect.{Config, Step}

  def init(_opts), do: {:ok, %{"ok" => true, "reason" => ""}}
  def step(_impl, %Step{action_taken: "init"}), do: {:ok, %{"ok" => true, "reason" => ""}}

  def step(_impl, %Step{action_taken: action}) do
    {:ok, validation_state(action)}
  end

  def from_implementation(impl), do: {:ok, impl}

  defp validation_state("RejectNoInvariantWithInvariant") do
    result(%Config{no_invariant: true, invariant: "safe"})
  end

  defp validation_state("RejectSearchWithObservation") do
    result(%Config{search_observations: true, observations: ["seen"]})
  end

  defp validation_state("RejectVeilMbtWithSymbolic") do
    result(%Config{backend: "veil", mbt: true, symbolic: true})
  end

  defp validation_state("AcceptVeilMbt") do
    result(%Config{backend: "veil", mbt: true, invariant: "safe"})
  end

  defp result(config) do
    case Config.validate(config) do
      {:ok, _} -> %{"ok" => true, "reason" => ""}
      {:error, {:invalid_config, reason}} -> %{"ok" => false, "reason" => Atom.to_string(reason)}
    end
  end
end

defmodule QuintConnect.SelfSpecValidationTest do
  use QuintConnect.Case, spec: "priv/specs/quint_connect_config_validation.qnt"

  @driver QuintConnect.SelfSpecValidationTest.Driver

  @tag :quint
  quint_run("rejects no_invariant with invariant",
    driver: @driver,
    step_action: "RejectNoInvariantWithInvariant",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )

  @tag :quint
  quint_run("rejects search_observations with observation",
    driver: @driver,
    step_action: "RejectSearchWithObservation",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )

  @tag :quint
  quint_run("rejects veil mbt with symbolic",
    driver: @driver,
    step_action: "RejectVeilMbtWithSymbolic",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )

  @tag :quint
  quint_run("accepts veil mbt",
    driver: @driver,
    step_action: "AcceptVeilMbt",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )
end
