defmodule QuintConnect.QuintCLI.Capabilities do
  @moduledoc """
  Detects Quint CLI flags via `quint <mode> --help` without pinning a Quint version.
  """

  @cache_table :quint_connect_cli_help

  @doc """
  Returns `true` when `executable` `mode --help` lists `flag` as a whole token.
  """
  @spec flag?(String.t(), :run | :test | :verify, String.t()) :: boolean()
  def flag?(executable \\ "quint", mode, flag) when is_binary(flag) do
    case help_text(executable, mode) do
      {:ok, text} -> listed?(text, flag)
      _ -> false
    end
  end

  defp listed?(text, flag) do
    Regex.match?(~r/(^|[^A-Za-z0-9_-])#{Regex.escape(flag)}([^A-Za-z0-9_-]|$)/, text)
  end

  @doc false
  @spec help_text(String.t(), :run | :test | :verify) :: {:ok, String.t()} | {:error, term()}
  def help_text(executable, mode) do
    ensure_table()

    key = {executable, mode}

    case :ets.lookup(@cache_table, key) do
      [{^key, text}] ->
        {:ok, text}

      [] ->
        fetch_help(executable, mode) |> cache(key)
    end
  end

  defp fetch_help(executable, mode) do
    cmd = to_string(mode)

    case System.cmd(executable, [cmd, "--help"], stderr_to_stdout: true) do
      {text, _status} -> {:ok, text}
    end
  rescue
    error in ErlangError -> {:error, {:quint_exec, error.original}}
  end

  defp cache({:ok, _} = ok, key) do
    :ets.insert(@cache_table, {key, elem(ok, 1)})
    ok
  end

  defp cache(error, _key), do: error

  defp ensure_table do
    case :ets.info(@cache_table) do
      :undefined -> :ets.new(@cache_table, [:named_table, :set, :protected])
      _ -> :ok
    end
  end
end
