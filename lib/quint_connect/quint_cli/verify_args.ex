defmodule QuintConnect.QuintCLI.VerifyArgs do
  @moduledoc false

  alias QuintConnect.Config
  alias QuintConnect.QuintCLI.Helpers

  import Helpers

  @spec build(String.t() | nil, Config.t()) :: [String.t()]
  def build(out_itf_path, %Config{} = config) do
    []
    |> append_verbosity(config.verbosity || 0)
    |> append_if_present("--init", config.init_action)
    |> append_if_present("--step", config.step_action)
    |> append_if_present("--max-steps", config.max_steps)
    |> append_if_present("--main", config.main_module)
    |> append_if_present("--backend", config.backend)
    |> append_if_present("--invariant", config.invariant)
    |> append_if_present("--temporal", config.temporal)
    |> append_many("--invariants", config.invariants)
    |> maybe_append("--no-invariant", config.no_invariant)
    |> append_repeat("--observation", config.observations)
    |> maybe_append("--search-observations", config.search_observations)
    |> append_if_present("--inductive-invariant", config.inductive_invariant)
    |> maybe_append("--random-transitions", config.random_transitions)
    |> append_if_present("--apalache-config", config.apalache_config)
    |> append_if_present("--apalache-version", config.apalache_version)
    |> append_if_present("--server-endpoint", config.server_endpoint)
    |> append_if_present("--tlc-config", config.tlc_config)
    |> append_if_present("--proofs", config.proofs)
    |> maybe_append("--trust-smt", config.trust_smt)
    |> append_if_present("--synthesize-invariant", config.synthesize_invariant)
    |> maybe_append("--symbolic", config.symbolic)
    |> append_many("--state-constraints", config.state_constraints)
    |> append_out_itf(out_itf_path)
    |> maybe_append("--mbt", veil_mbt?(config))
  end

  defp append_out_itf(acc, nil), do: acc
  defp append_out_itf(acc, path), do: append_pair(acc, "--out-itf", path)

  defp veil_mbt?(%Config{mbt: true, backend: "veil"}), do: true
  defp veil_mbt?(_config), do: false
end
