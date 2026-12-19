defmodule QuintConnect.Veil do
  @moduledoc """
  Thin wrapper around `quint veil status` and `quint veil install`.

  Does not run during `quint_verify`; call these explicitly before Veil checks.
  """

  @type cmd_result :: %{exit_status: non_neg_integer(), stdout: String.t()}

  @doc """
  Runs `quint veil status`.
  """
  @spec status(keyword()) :: {:ok, cmd_result()} | {:error, term()}
  def status(opts \\ []), do: run(["veil", "status"], opts)

  @doc """
  Runs `quint veil install`.
  """
  @spec install(keyword()) :: {:ok, cmd_result()} | {:error, term()}
  def install(opts \\ []), do: run(["veil", "install"], opts)

  defp run(argv, opts) do
    executable = Keyword.get(opts, :quint_executable, "quint")
    cwd = Keyword.get(opts, :cwd, File.cwd!())

    {stdout, exit_status} =
      System.cmd(executable, argv, cd: cwd, stderr_to_stdout: true)

    {:ok, %{stdout: stdout, exit_status: exit_status}}
  rescue
    error in ErlangError -> {:error, {:quint_exec, error.original}}
  end
end
