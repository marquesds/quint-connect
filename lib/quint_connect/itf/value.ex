defmodule QuintConnect.ITF.Value do
  @moduledoc """
  Normalizes ITF-encoded Quint values into Elixir terms.

  Big integers become integers, ITF maps become maps, sets become `MapSet`s,
  tuples become Elixir tuples, and variants stay as `%{"tag" => ..., "value" => ...}`.
  """

  @type normalized :: term()

  @doc """
  Normalizes one decoded JSON value.
  """
  @spec normalize(term()) :: {:ok, normalized()} | {:error, term()}
  def normalize(%{"#bigint" => value}), do: parse_bigint(value)
  def normalize(%{"#map" => pairs}), do: map_pairs(pairs)
  def normalize(%{"#set" => values}), do: normalize_set(values)
  def normalize(%{"#tup" => values}), do: normalize_tuple(values)
  def normalize(%{"tag" => _} = value), do: normalize_variant(value)
  def normalize(value) when is_map(value), do: normalize_map(value)
  def normalize(value) when is_list(value), do: normalize_list(value)
  def normalize(value), do: {:ok, value}

  defp parse_bigint(value) when is_integer(value), do: {:ok, value}

  defp parse_bigint(value) when is_binary(value) do
    case Integer.parse(value) do
      {integer, ""} -> {:ok, integer}
      _ -> {:error, {:invalid_bigint, value}}
    end
  end

  defp map_pairs(pairs) when is_list(pairs) do
    reduce_ok(pairs, %{}, &put_pair/2)
  end

  defp map_pairs(value), do: {:error, {:invalid_map, value}}

  defp put_pair([key, value], acc) do
    with {:ok, k} <- normalize(key), {:ok, v} <- normalize(value), do: {:ok, Map.put(acc, k, v)}
  end

  defp put_pair(value, _acc), do: {:error, {:invalid_map_pair, value}}

  defp normalize_set(values) when is_list(values) do
    with {:ok, items} <- normalize_list(values), do: {:ok, MapSet.new(items)}
  end

  defp normalize_set(value), do: {:error, {:invalid_set, value}}

  defp normalize_tuple(values) when is_list(values) do
    with {:ok, items} <- normalize_list(values), do: {:ok, List.to_tuple(items)}
  end

  defp normalize_tuple(value), do: {:error, {:invalid_tuple, value}}

  defp normalize_variant(%{"value" => value} = map) do
    with {:ok, normalized} <- normalize(value), do: {:ok, %{map | "value" => normalized}}
  end

  defp normalize_variant(map), do: {:ok, map}

  defp normalize_map(map), do: reduce_ok(Map.to_list(map), %{}, &put_entry/2)

  defp put_entry({key, value}, acc) do
    with {:ok, normalized} <- normalize(value), do: {:ok, Map.put(acc, key, normalized)}
  end

  defp normalize_list(values), do: reduce_ok(values, [], &append_value/2)

  defp append_value(value, acc) do
    with {:ok, normalized} <- normalize(value), do: {:ok, [normalized | acc]}
  end

  defp reduce_ok(values, acc, fun) do
    Enum.reduce_while(values, {:ok, acc}, &reduce_one(&1, &2, fun))
    |> then(fn
      {:ok, list} when is_list(list) -> {:ok, Enum.reverse(list)}
      other -> other
    end)
  end

  defp reduce_one(value, {:ok, acc}, fun) do
    case fun.(value, acc) do
      {:ok, next} -> {:cont, {:ok, next}}
      error -> {:halt, error}
    end
  end
end
