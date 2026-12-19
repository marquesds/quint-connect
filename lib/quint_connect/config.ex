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
    :proofs,
    :synthesize_invariant,
    state_path: [],
    nondet_path: [],
    invariants: [],
    witnesses: [],
    hide: [],
    observations: [],
    state_constraints: [],
    verbosity: nil,
    seed: nil,
    n_traces: 100,
    init_action: "init",
    step_action: "step",
    random_transitions: false,
    no_invariant: false,
    search_observations: false,
    trust_smt: false,
    symbolic: false,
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
          proofs: String.t() | nil,
          synthesize_invariant: String.t() | nil,
          invariants: [String.t()],
          witnesses: [String.t()],
          hide: [String.t()],
          observations: [String.t()],
          state_constraints: [String.t()],
          test_name: String.t() | nil,
          init_action: String.t(),
          step_action: String.t(),
          backend: String.t() | nil,
          random_transitions: boolean(),
          no_invariant: boolean(),
          search_observations: boolean(),
          trust_smt: boolean(),
          symbolic: boolean(),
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
    case QuintConnect.Config.Validation.check(config) do
      :ok -> {:ok, config}
      error -> error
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

  @doc false
  @spec write_verify_itf?(t(), keyword()) :: boolean()
  def write_verify_itf?(%__MODULE__{} = config, runner_opts) do
    Keyword.get(runner_opts, :write_itf, false) or
      (config.backend == "veil" and config.mbt and veil_verify_mbt_available?(config))
  end

  defp veil_verify_mbt_available?(%__MODULE__{} = config) do
    QuintConnect.QuintCLI.Capabilities.flag?(config.quint_executable, :verify, "--mbt")
  end

  defp put_opt({key, value}, config) when is_atom(key) do
    if Map.has_key?(config, key), do: Map.put(config, key, value), else: config
  end

  defp random_seed, do: "0x" <> Base.encode16(:crypto.strong_rand_bytes(4), case: :lower)
end
