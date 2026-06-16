defmodule QuintConnect.Config do
  @moduledoc """
  Options for Quint subprocess invocation, replay, and verification.

  `state_path` narrows the comparable state. `nondet_path` points at a sum-type
  action record when a spec does not use Quint's built-in MBT metadata.
  """

  defstruct [
    :max_steps,
    :max_samples,
    :main_module,
    :backend,
    :n_threads,
    :invariant,
    :temporal,
    :inductive_invariant,
    :apalache_config,
    :tlc_config,
    :apalache_version,
    :server_endpoint,
    :test_name,
    state_path: [],
    nondet_path: [],
    invariants: [],
    witnesses: [],
    hide: [],
    verbosity: nil,
    seed: nil,
    n_traces: 100,
    init_action: "init",
    step_action: "step",
    random_transitions: false,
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
          n_threads: pos_integer() | nil,
          invariant: String.t() | nil,
          temporal: String.t() | nil,
          inductive_invariant: String.t() | nil,
          apalache_config: String.t() | nil,
          tlc_config: String.t() | nil,
          apalache_version: String.t() | nil,
          server_endpoint: String.t() | nil,
          invariants: [String.t()],
          witnesses: [String.t()],
          hide: [String.t()],
          test_name: String.t() | nil,
          init_action: String.t(),
          step_action: String.t(),
          backend: String.t() | nil,
          random_transitions: boolean(),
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
      invalid_positive?(config.n_threads) -> {:error, {:invalid_config, :n_threads}}
      invalid_path?(config.state_path) -> {:error, {:invalid_config, :state_path}}
      invalid_path?(config.nondet_path) -> {:error, {:invalid_config, :nondet_path}}
      invalid_string_list?(config.invariants) -> {:error, {:invalid_config, :invariants}}
      invalid_string_list?(config.witnesses) -> {:error, {:invalid_config, :witnesses}}
      invalid_string_list?(config.hide) -> {:error, {:invalid_config, :hide}}
      true -> {:ok, config}
    end
  end

  @doc false
  @spec trace_count(t(), :run | :test) :: pos_integer()
  def trace_count(%__MODULE__{} = config, :test), do: config.max_samples || 100
  def trace_count(%__MODULE__{} = config, :run), do: config.max_samples || config.n_traces

  @doc false
  @spec ensure_seed(t()) :: t()
  def ensure_seed(%__MODULE__{seed: nil} = config) do
    %{config | seed: System.get_env("QUINT_SEED") || random_seed()}
  end

  def ensure_seed(%__MODULE__{} = config), do: config

  defp put_opt({key, value}, config) when is_atom(key) do
    if Map.has_key?(config, key), do: Map.put(config, key, value), else: config
  end

  defp invalid_path?(path), do: not is_list(path) or Enum.any?(path, &not_binary?/1)
  defp invalid_string_list?(values), do: not is_list(values) or Enum.any?(values, &not_binary?/1)
  defp invalid_positive?(nil), do: false
  defp invalid_positive?(value), do: not is_integer(value) or value < 1
  defp not_binary?(value), do: not is_binary(value)
  defp random_seed, do: "0x" <> Base.encode16(:crypto.strong_rand_bytes(4), case: :lower)
end
