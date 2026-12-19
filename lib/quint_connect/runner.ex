defmodule QuintConnect.Runner do
  @moduledoc """
  Runs Quint and lists emitted ITF traces when the command writes them.
  """

  alias QuintConnect.{Config, QuintCLI}

  @type result :: %{
          trace_dir: String.t(),
          exit_status: non_neg_integer(),
          stdout: String.t(),
          seed: String.t() | nil,
          itf_paths: [String.t()]
        }

  @doc """
  Invokes Quint under a fresh temp directory.

  Options:

    * `:mode` — `:run`, `:test`, or `:verify`
    * `:write_itf` — for `:verify`, pass `--out-itf` (default `false`)
  """
  @spec run(String.t(), keyword()) :: {:ok, result()} | {:error, term()}
  def run(spec_path, opts \\ []) do
    mode = mode(opts)

    with {:ok, config} <- config(opts, mode),
         {:ok, spec_abs} <- spec_path(spec_path, opts),
         {:ok, trace_dir} <- trace_dir(),
         {:ok, {stdout, exit_status}} <- quint(spec_abs, trace_dir, config, mode, opts) do
      {:ok, result(trace_dir, stdout, exit_status, config.seed)}
    end
  end

  defp config(opts, mode) do
    opts
    |> Keyword.get(:config, Config.default())
    |> config_value()
    |> ensure_seed()
    |> maybe_clear_seed(mode)
  end

  defp config_value(%Config{} = config), do: Config.validate(config)
  defp config_value(opts) when is_list(opts), do: Config.new(opts)
  defp ensure_seed({:ok, config}), do: {:ok, Config.ensure_seed(config)}
  defp ensure_seed(error), do: error
  defp maybe_clear_seed({:ok, config}, :verify), do: {:ok, %{config | seed: nil}}
  defp maybe_clear_seed(result, _mode), do: result

  defp spec_path(spec_path, opts) do
    cwd = Keyword.get(opts, :cwd, File.cwd!())
    spec_abs = Path.expand(spec_path, cwd)
    if File.exists?(spec_abs), do: {:ok, spec_abs}, else: {:error, {:spec_not_found, spec_abs}}
  end

  defp trace_dir do
    path = Path.join(System.tmp_dir!(), "quint_connect_" <> random_hex())

    case File.mkdir_p(path) do
      :ok -> {:ok, path}
      {:error, reason} -> {:error, {:mkdir, reason}}
    end
  end

  defp quint(spec_abs, trace_dir, config, mode, opts) do
    out_itf = out_itf_path(trace_dir, mode, opts, config)
    argv = QuintCLI.argv(spec_abs, out_itf, config, mode: mode)
    run_command(config.quint_executable, argv, opts, config)
  end

  defp run_command(executable, argv, opts, config) do
    {:ok, System.cmd(executable, argv, cmd_opts(opts, config))}
  rescue
    error in ErlangError -> {:error, {:quint_exec, error.original}}
  end

  defp cmd_opts(opts, config) do
    [
      cd: Keyword.get(opts, :cwd, File.cwd!()),
      env: QuintCLI.merged_env(config),
      stderr_to_stdout: true
    ]
  end

  defp mode(opts), do: Keyword.get(opts, :mode, :run)

  defp out_itf_path(trace_dir, :verify, opts, config) do
    if Keyword.get(opts, :write_itf, false) or Config.write_verify_itf?(config, opts) do
      Path.join(trace_dir, "verify.itf.json")
    else
      nil
    end
  end

  defp out_itf_path(trace_dir, mode, _opts, _config),
    do: Path.join(trace_dir, "#{mode}_{seq}.itf.json")

  defp result(trace_dir, stdout, exit_status, seed) do
    %{
      trace_dir: trace_dir,
      exit_status: exit_status,
      stdout: stdout,
      seed: seed,
      itf_paths: itf_paths(trace_dir)
    }
  end

  defp itf_paths(trace_dir),
    do: trace_dir |> Path.join("*.itf.json") |> Path.wildcard() |> Enum.sort()

  defp random_hex, do: :crypto.strong_rand_bytes(8) |> Base.encode16(case: :lower)
end
