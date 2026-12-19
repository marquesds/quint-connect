defmodule QuintConnect.QuintCLI.RunArgs do
  @moduledoc false

  alias QuintConnect.Config
  alias QuintConnect.QuintCLI.Helpers

  import Helpers

  @spec build(String.t(), Config.t()) :: [String.t()]
  def build(out_itf_path, %Config{} = config) do
    []
    |> append_seed(config.seed)
    |> append_pair("--max-samples", Config.trace_count(config, :run))
    |> append_pair("--n-traces", Config.trace_count(config, :run))
    |> append_pair("--out-itf", out_itf_path)
    |> maybe_append("--mbt", config.mbt)
    |> append_verbosity(config.verbosity || 0)
    |> append_if_present("--init", config.init_action)
    |> append_if_present("--step", config.step_action)
    |> append_if_present("--max-steps", config.max_steps)
    |> append_if_present("--main", config.main_module)
    |> append_if_present("--backend", config.backend)
    |> append_if_present("--n-threads", config.n_threads)
    |> append_if_present("--invariant", config.invariant)
    |> append_many("--invariants", config.invariants)
    |> maybe_append("--no-invariant", config.no_invariant)
    |> append_repeat("--observation", config.observations)
    |> append_many("--witnesses", config.witnesses)
    |> append_many("--hide", config.hide)
  end
end
