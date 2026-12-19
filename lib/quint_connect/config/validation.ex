defmodule QuintConnect.Config.Validation do
  @moduledoc false

  alias QuintConnect.Config

  @spec check(Config.t()) :: :ok | {:error, term()}
  def check(%Config{} = config) do
    with :ok <- scalar_checks(config),
         :ok <- property_flags(config),
         :ok <- veil_mbt_flags(config) do
      :ok
    end
  end

  defp scalar_checks(config) do
    cond do
      config.n_traces < 1 ->
        {:error, {:invalid_config, :n_traces}}

      invalid_positive?(config.n_threads) ->
        {:error, {:invalid_config, :n_threads}}

      invalid_path?(config.state_path) ->
        {:error, {:invalid_config, :state_path}}

      invalid_path?(config.nondet_path) ->
        {:error, {:invalid_config, :nondet_path}}

      invalid_string_list?(config.invariants) ->
        {:error, {:invalid_config, :invariants}}

      invalid_string_list?(config.witnesses) ->
        {:error, {:invalid_config, :witnesses}}

      invalid_string_list?(config.hide) ->
        {:error, {:invalid_config, :hide}}

      invalid_string_list?(config.observations) ->
        {:error, {:invalid_config, :observations}}

      invalid_string_list?(config.state_constraints) ->
        {:error, {:invalid_config, :state_constraints}}

      true ->
        :ok
    end
  end

  defp property_flags(config) do
    cond do
      config.no_invariant and invariant_selected?(config) ->
        {:error, {:invalid_config, :no_invariant_with_invariants}}

      config.search_observations and config.observations != [] ->
        {:error, {:invalid_config, :search_observations_with_observation}}

      config.search_observations and config.inductive_invariant != nil ->
        {:error, {:invalid_config, :search_observations_with_inductive}}

      config.observations != [] and config.inductive_invariant != nil ->
        {:error, {:invalid_config, :observation_with_inductive}}

      true ->
        :ok
    end
  end

  defp veil_mbt_flags(%Config{mbt: true, backend: "veil"} = config) do
    if veil_mbt_blocked?(config),
      do: {:error, {:invalid_config, :veil_mbt_with_proof_modes}},
      else: :ok
  end

  defp veil_mbt_flags(_config), do: :ok

  defp veil_mbt_blocked?(config) do
    config.inductive_invariant != nil or config.proofs != nil or
      config.synthesize_invariant != nil or config.symbolic
  end

  defp invariant_selected?(config),
    do: config.invariant != nil or config.invariants != []

  defp invalid_path?(path), do: not is_list(path) or Enum.any?(path, &not_binary?/1)
  defp invalid_string_list?(values), do: not is_list(values) or Enum.any?(values, &not_binary?/1)
  defp invalid_positive?(nil), do: false
  defp invalid_positive?(value), do: not is_integer(value) or value < 1
  defp not_binary?(value), do: not is_binary(value)
end
