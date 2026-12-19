defmodule QuintConnect.ITF.Trace do
  @moduledoc """
  Decoder for Informal Trace Format JSON emitted by Quint.
  """

  alias QuintConnect.ITF.Value

  defstruct [:meta, :vars, :states, :loop]

  @type t :: %__MODULE__{
          meta: map() | nil,
          vars: list() | nil,
          states: list() | nil,
          loop: term()
        }

  @doc """
  Decode ITF JSON binary into `#{inspect(__MODULE__)}`.
  """
  @spec decode(String.t()) :: {:ok, t()} | {:error, term()}
  def decode(binary) when is_binary(binary) do
    with {:ok, %{} = map} <- Jason.decode(binary) do
      from_map(map)
    else
      {:ok, _} -> {:error, :invalid_map}
      {:error, _} = error -> error
    end
  end

  @doc """
  Returns `true` when the trace includes Quint MBT metadata (`mbt::actionTaken`).
  """
  @spec mbt?(t()) :: boolean()
  def mbt?(%__MODULE__{vars: vars}) when is_list(vars), do: "mbt::actionTaken" in vars

  def mbt?(%__MODULE__{states: [state | _]}) when is_map(state),
    do: Map.has_key?(state, "mbt::actionTaken")

  def mbt?(_trace), do: false

  @doc """
  Decode ITF JSON file.
  """
  @spec from_file(Path.t()) :: {:ok, t()} | {:error, term()}
  def from_file(path), do: path |> File.read() |> decode_file()

  @doc """
  Decode ITF JSON binary and raise on failure.
  """
  @spec decode!(String.t()) :: t()
  def decode!(binary) when is_binary(binary) do
    case decode(binary) do
      {:ok, trace} ->
        trace

      {:error, %Jason.DecodeError{} = e} ->
        raise e

      {:error, :invalid_map} ->
        raise ArgumentError, "ITF root must be a JSON object"

      {:error, other} ->
        raise ArgumentError, "invalid ITF: #{inspect(other)}"
    end
  end

  @doc false
  @spec from_map(map()) :: {:ok, t()} | {:error, term()}
  def from_map(map) when is_map(map) do
    with {:ok, states} <- states_from(map) do
      {:ok, %__MODULE__{meta: map["#meta"], vars: map["vars"], states: states, loop: map["loop"]}}
    end
  end

  defp decode_file({:ok, binary}), do: decode(binary)
  defp decode_file({:error, reason}), do: {:error, {:read_itf, reason}}

  defp states_from(map), do: map |> Map.get("states", []) |> normalize_states()

  defp normalize_states(states) when is_list(states) do
    Enum.reduce_while(states, {:ok, []}, &append_state/2)
    |> then(fn
      {:ok, values} -> {:ok, Enum.reverse(values)}
      error -> error
    end)
  end

  defp normalize_states(value), do: {:error, {:invalid_states, value}}

  defp append_state(state, {:ok, acc}) do
    case Value.normalize(state) do
      {:ok, value} -> {:cont, {:ok, [value | acc]}}
      error -> {:halt, error}
    end
  end
end
