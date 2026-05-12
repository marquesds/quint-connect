defmodule QuintConnect.Replay do
  @moduledoc """
  Replays decoded Quint traces through an Elixir driver.
  """

  alias QuintConnect.{Config, ITF.Trace, Replay.Error, Step}

  @doc """
  Replays every ITF state as one driver step.
  """
  @spec run(module(), Trace.t(), keyword()) :: :ok | {:error, Error.t()}
  def run(driver, %Trace{} = trace, opts \\ []) when is_atom(driver) do
    with {:ok, config} <- config_for(driver, opts),
         {:ok, impl} <- init_driver(driver, opts) do
      replay_states(driver, trace.states || [], impl, config)
    else
      {:error, %Error{} = error} -> {:error, error}
      {:error, reason} -> {:error, error(reason)}
    end
  end

  defp config_for(driver, opts) do
    base = if function_exported?(driver, :config, 0), do: driver.config(), else: Config.default()
    opts |> Keyword.get(:config, base) |> config_value()
  end

  defp config_value(%Config{} = config), do: Config.validate(config)
  defp config_value(opts) when is_list(opts), do: Config.new(opts)

  defp init_driver(driver, opts) do
    if function_exported?(driver, :init, 1), do: driver.init(opts), else: {:ok, nil}
  end

  defp replay_states(driver, states, impl, config) do
    states
    |> Enum.with_index()
    |> Enum.reduce_while({:ok, impl}, &replay_one(driver, config, &1, &2))
    |> finish()
  end

  defp replay_one(driver, config, {state, index}, {:ok, impl}) do
    case step_once(driver, config, state, index, impl) do
      {:ok, next} -> {:cont, {:ok, next}}
      {:error, reason} -> {:halt, {:error, reason}}
    end
  end

  defp step_once(driver, config, state, index, impl) do
    with {:ok, step} <- step_from(state, config, index),
         :ok <- reject_anonymous(step, index),
         {:ok, next} <- apply_step(driver, impl, step, index),
         :ok <- compare_state(driver, next, step, index) do
      {:ok, next}
    end
  end

  defp step_from(state, config, index) do
    case Step.from_state(state, config) do
      {:ok, step} -> {:ok, step}
      {:error, reason} -> {:error, error(reason, index)}
    end
  end

  defp reject_anonymous(%Step{action_taken: ""}, index),
    do: {:error, error(:anonymous_action, index)}

  defp reject_anonymous(_step, _index), do: :ok

  defp apply_step(driver, impl, step, index) do
    case driver.step(impl, step) do
      {:ok, next} -> {:ok, next}
      {:error, reason} -> {:error, error(reason, index, step)}
    end
  end

  defp compare_state(driver, impl, step, index) do
    if function_exported?(driver, :from_implementation, 1) do
      compare_projected(driver, impl, step, index)
    else
      :ok
    end
  end

  defp compare_projected(driver, impl, step, index) do
    case driver.from_implementation(impl) do
      {:ok, state} -> assert_state(state, step, index)
      {:error, reason} -> {:error, error(reason, index, step)}
    end
  end

  defp assert_state(state, %Step{state: state}, _index), do: :ok

  defp assert_state(implementation, step, index) do
    {:error,
     error(:state_mismatch, index, step, %{implementation: implementation, spec: step.state})}
  end

  defp finish({:ok, _impl}), do: :ok
  defp finish({:error, %Error{} = error}), do: {:error, error}

  defp error(reason, index \\ nil, step \\ nil, details \\ nil) do
    %Error{reason: reason, step_index: index, step: step, details: details}
  end
end
