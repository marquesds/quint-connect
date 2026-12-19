defmodule QuintConnect.QuintCLI.Helpers do
  @moduledoc false

  @doc false
  def append_if_present(acc, _flag, nil), do: acc
  def append_if_present(acc, flag, value), do: append_pair(acc, flag, value)

  @doc false
  def append_pair(acc, flag, value), do: acc ++ [flag, to_string(value)]

  @doc false
  def append_many(acc, _flag, []), do: acc
  def append_many(acc, flag, values), do: acc ++ [flag | Enum.map(values, &to_string/1)]

  @doc false
  def append_repeat(acc, _flag, []), do: acc

  def append_repeat(acc, flag, values) do
    Enum.reduce(values, acc, fn value, list -> append_pair(list, flag, value) end)
  end

  @doc false
  def maybe_append(acc, _flag, false), do: acc
  def maybe_append(acc, flag, true), do: acc ++ [flag]

  @doc false
  def append_seed(acc, nil), do: acc
  def append_seed(acc, seed), do: append_pair(acc, "--seed", seed)

  @doc false
  def append_verbosity(acc, v) when is_integer(v), do: append_pair(acc, "--verbosity", v)

  def append_verbosity(acc, v) when is_binary(v) do
    case Integer.parse(v) do
      {n, _} -> append_pair(acc, "--verbosity", n)
      :error -> append_pair(acc, "--verbosity", v)
    end
  end

  @doc false
  def put_env_if(env, _key, nil), do: env
  def put_env_if(env, key, value), do: List.keystore(env, key, 0, {key, value})

  @doc false
  def verbosity_string(nil), do: nil
  def verbosity_string(v) when is_integer(v), do: Integer.to_string(v)
  def verbosity_string(v) when is_binary(v), do: v
end
