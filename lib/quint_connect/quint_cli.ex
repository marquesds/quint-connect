defmodule QuintConnect.QuintCLI do
  @moduledoc """
  Builds `quint run`, `quint test`, and `quint verify` argument lists and
  environment for `System.cmd/3`.
  """

  alias QuintConnect.Config
  alias QuintConnect.QuintCLI.{Capabilities, Helpers, RunArgs, VerifyArgs}

  import Helpers

  @type mode :: :run | :test | :verify

  @doc """
  argv for `System.cmd(executable, argv, opts)` — **does not** include the executable name.

  `out_itf` should include `{seq}` for trace-producing modes when applicable.
  """
  @spec argv(String.t(), String.t() | nil, Config.t(), keyword()) :: [String.t()]
  def argv(spec_path, out_itf_path, %Config{} = config, opts \\ []) do
    mode = Keyword.get(opts, :mode, :run)
    base_args(mode, spec_path) ++ mode_args(mode, out_itf_path, config)
  end

  @doc """
  Environment list for `System.cmd/3`.
  """
  @spec merged_env(Config.t()) :: [{String.t(), String.t()}]
  def merged_env(%Config{} = config) do
    System.get_env()
    |> Map.to_list()
    |> put_env_if("QUINT_SEED", config.seed)
    |> put_env_if("QUINT_VERBOSE", verbosity_string(config.verbosity))
  end

  defp base_args(:test, spec_path), do: ["test", spec_path]
  defp base_args(:run, spec_path), do: ["run", spec_path]
  defp base_args(:verify, spec_path), do: ["verify", spec_path]

  defp mode_args(:test, out_itf_path, config) do
    []
    |> append_seed(config.seed)
    |> append_pair("--match", "^#{config.test_name}$")
    |> append_pair("--max-samples", Config.trace_count(config, :test))
    |> append_pair("--out-itf", out_itf_path)
    |> append_verbosity(config.verbosity || 0)
    |> append_if_present("--main", config.main_module)
    |> append_if_present("--backend", config.backend)
  end

  defp mode_args(:run, out_itf_path, config), do: RunArgs.build(out_itf_path, config)

  defp mode_args(:verify, out_itf_path, config) do
    out_itf_path
    |> VerifyArgs.build(config)
    |> drop_unsupported_verify_mbt(config)
  end

  defp drop_unsupported_verify_mbt(argv, config) do
    if drop_verify_mbt?(argv, config), do: List.delete(argv, "--mbt"), else: argv
  end

  defp drop_verify_mbt?(argv, config) do
    "--mbt" in argv and not Capabilities.flag?(config.quint_executable, :verify, "--mbt")
  end
end
