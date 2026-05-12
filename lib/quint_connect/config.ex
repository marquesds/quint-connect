defmodule QuintConnect.Config do
  @moduledoc """
  Options for Quint subprocess invocation and replay.

  `state_path` narrows the comparable state. `nondet_path` points at a sum-type
  action record when a spec does not use Quint's built-in MBT metadata.
  """

  defstruct [
    :max_steps,
    :max_samples,
    :main_module,
    :backend,
    :test_name,
    state_path: [],
    nondet_path: [],
    verbosity: nil,
    seed: nil,
    n_traces: 100,
    init_action: "init",
    step_action: "step",
    mbt: true,
    quint_executable: "quint"
  ]

  @type path :: [String.t()]

  @type t :: %__MODULE__{
          state_path: path(),
          nondet_path: path(),
          verbosity: String.t() | integer() | nil,
          seed: String.t() | nil,
          n_traces: pos_integer(),
          max_steps: pos_integer() | nil,
          max_samples: pos_integer() | nil,
          main_module: String.t() | nil,
          test_name: String.t() | nil,
          init_action: String.t(),
          step_action: String.t(),
          backend: String.t() | nil,
          mbt: boolean(),
          quint_executable: String.t()
        }

  @doc """
  Default configuration, merging `QUINT_VERBOSE` and `QUINT_SEED` when set.
  """
  @spec default() :: t()
  def default do
    %__MODULE__{
      verbosity: System.get_env("QUINT_VERBOSE"),
      seed: System.get_env("QUINT_SEED")
    }
  end

  @doc """
  Builds a validated config from keyword options.
  """
  @spec new(keyword()) :: {:ok, t()} | {:error, term()}
  def new(opts \\ []) do
    default()
    |> merge(opts)
    |> validate()
  end

  @doc false
  @spec merge(t(), keyword()) :: t()
  def merge(%__MODULE__{} = config, opts) do
    Enum.reduce(opts, config, &put_opt/2)
  end

  @doc false
  @spec validate(t()) :: {:ok, t()} | {:error, term()}
  def validate(%__MODULE__{} = config) do
    cond do
      config.n_traces < 1 -> {:error, {:invalid_config, :n_traces}}
      invalid_path?(config.state_path) -> {:error, {:invalid_config, :state_path}}
      invalid_path?(config.nondet_path) -> {:error, {:invalid_config, :nondet_path}}
      true -> {:ok, config}
    end
  end

  @doc false
  @spec trace_count(t(), :run | :test) :: pos_integer()
  def trace_count(%__MODULE__{} = config, :test), do: config.max_samples || 100
  def trace_count(%__MODULE__{} = config, :run), do: config.max_samples || config.n_traces

  defp put_opt({key, value}, config) when is_atom(key) do
    if Map.has_key?(config, key), do: Map.put(config, key, value), else: config
  end

  defp invalid_path?(path), do: not is_list(path) or Enum.any?(path, &not_binary?/1)
  defp not_binary?(value), do: not is_binary(value)
end
