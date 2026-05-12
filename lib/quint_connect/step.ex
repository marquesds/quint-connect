defmodule QuintConnect.Step do
  @moduledoc """
  One replayable Quint step extracted from an ITF state.
  """

  alias QuintConnect.Config

  defstruct [:action_taken, nondet_picks: %{}, state: %{}]

  @type t :: %__MODULE__{
          action_taken: String.t(),
          nondet_picks: map(),
          state: term()
        }

  @doc false
  @spec from_state(map(), Config.t()) :: {:ok, t()} | {:error, term()}
  def from_state(state, %Config{} = config) when is_map(state) do
    state
    |> Map.drop(["#meta"])
    |> from_clean_state(config)
  end

  @doc """
  Returns required nondeterministic pick by name.
  """
  @spec nondet(t(), String.t() | atom()) :: {:ok, term()} | {:error, term()}
  def nondet(%__MODULE__{} = step, name), do: fetch_pick(step.nondet_picks, to_string(name))

  @doc """
  Returns optional nondeterministic pick by name.
  """
  @spec optional_nondet(t(), String.t() | atom()) :: {:ok, term() | nil}
  def optional_nondet(%__MODULE__{} = step, name),
    do: {:ok, Map.get(step.nondet_picks, to_string(name))}

  @doc """
  Returns `true` when this step represents an action.
  """
  @spec action?(t(), String.t() | atom()) :: boolean()
  def action?(%__MODULE__{} = step, action), do: step.action_taken == to_string(action)

  defp from_clean_state(state, %{nondet_path: []} = config), do: from_mbt_state(state, config)
  defp from_clean_state(state, config), do: from_custom_state(state, config)

  defp from_mbt_state(state, config) do
    with {:ok, action} <- fetch_string(state, "mbt::actionTaken"),
         {:ok, picks} <- extract_picks(Map.get(state, "mbt::nondetPicks", %{})) do
      {:ok, build(action, picks, state, config)}
    end
  end

  defp from_custom_state(state, config) do
    with {:ok, action_record} <- path_fetch(state, config.nondet_path),
         {:ok, action} <- action_from_record(action_record),
         {:ok, picks} <- picks_from_record(action_record) do
      {:ok, build(action, picks, state, config)}
    end
  end

  defp build(action, picks, state, config) do
    %__MODULE__{action_taken: action, nondet_picks: picks, state: comparable_state(state, config)}
  end

  defp comparable_state(state, config) do
    state
    |> Map.drop(["mbt::actionTaken", "mbt::nondetPicks"])
    |> value_at(config.state_path)
  end

  defp action_from_record(%{"tag" => action}), do: {:ok, action}
  defp action_from_record(value), do: {:error, {:invalid_action_record, value}}

  defp picks_from_record(%{"value" => value}), do: extract_picks(value)
  defp picks_from_record(_value), do: {:ok, %{}}

  defp extract_picks(value) when value in [%{}, {}], do: {:ok, %{}}
  defp extract_picks(value) when is_map(value), do: normalize_picks(value)
  defp extract_picks(value), do: {:error, {:invalid_nondet_picks, value}}

  defp normalize_picks(map) do
    Enum.reduce(map, {:ok, %{}}, &put_pick/2)
  end

  defp put_pick({_name, %{"tag" => "None"}}, {:ok, acc}), do: {:ok, acc}

  defp put_pick({name, %{"tag" => "Some", "value" => value}}, {:ok, acc}),
    do: {:ok, Map.put(acc, name, value)}

  defp put_pick({name, value}, {:ok, acc}), do: {:ok, Map.put(acc, name, value)}

  defp fetch_string(map, key) do
    case Map.fetch(map, key) do
      {:ok, value} when is_binary(value) -> {:ok, value}
      _ -> {:error, {:missing_key, key}}
    end
  end

  defp fetch_pick(map, key) do
    case Map.fetch(map, key) do
      {:ok, value} -> {:ok, value}
      :error -> {:error, {:missing_nondet, key}}
    end
  end

  defp path_fetch(value, []), do: {:ok, value}

  defp path_fetch(%{} = map, [key | rest]),
    do: map |> Map.fetch(key) |> path_fetch_next(rest, key)

  defp path_fetch(_value, path), do: {:error, {:missing_path, path}}

  defp path_fetch_next({:ok, value}, rest, _key), do: path_fetch(value, rest)
  defp path_fetch_next(:error, _rest, key), do: {:error, {:missing_path, key}}

  defp value_at(value, []), do: value
  defp value_at(%{} = map, [key | rest]), do: map |> Map.get(key) |> value_at(rest)
  defp value_at(_value, _path), do: nil
end
