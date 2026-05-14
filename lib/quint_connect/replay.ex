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
      driver |> replay_states(trace.states || [], impl, config) |> add_context(opts)
    else
      {:error, %Error{} = error} -> {:error, context(error, opts)}
      {:error, reason} -> {:error, error(reason, opts)}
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
      {:error, reason} -> {:error, error(reason, index: index)}
    end
  end

  defp reject_anonymous(%Step{action_taken: ""}, index),
    do: {:error, error(:anonymous_action, index: index)}

  defp reject_anonymous(_step, _index), do: :ok

  defp apply_step(driver, impl, step, index) do
    case driver.step(impl, step) do
      {:ok, next} -> {:ok, next}
      {:error, reason} -> {:error, error(reason, index: index, step: step)}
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
      {:error, reason} -> {:error, error(reason, index: index, step: step)}
    end
  end

  defp assert_state(state, %Step{state: state}, _index), do: :ok

  defp assert_state(implementation, step, index) do
    {:error,
     error(:state_mismatch,
       index: index,
       step: step,
       details: mismatch(implementation, step.state)
     )}
  end

  defp finish({:ok, _impl}), do: :ok
  defp finish({:error, %Error{} = error}), do: {:error, error}

  defp add_context(:ok, _opts), do: :ok
  defp add_context({:error, %Error{} = error}, opts), do: {:error, context(error, opts)}

  defp error(reason, opts) do
    %Error{
      reason: reason,
      step_index: opts[:index],
      step: opts[:step],
      details: opts[:details]
    }
  end

  defp context(%Error{} = error, opts),
    do: %{error | trace_index: opts[:trace_index], seed: opts[:seed]}

  defp mismatch(implementation, spec) do
    %{implementation: implementation, spec: spec, diff: mismatch_text(implementation, spec)}
  end

  defp mismatch_text(implementation, spec) do
    """
    state mismatch:
    --- specification
    #{inspect(spec, pretty: true)}
    +++ implementation
    #{inspect(implementation, pretty: true)}
    """
  end
end
