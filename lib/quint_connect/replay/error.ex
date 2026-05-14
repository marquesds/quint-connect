defmodule QuintConnect.Replay.Error do
  @moduledoc """
  Structured replay failure.
  """

  defexception [:reason, :step_index, :trace_index, :seed, :step, :details]

  @type t :: %__MODULE__{
          reason: term(),
          step_index: non_neg_integer() | nil,
          trace_index: pos_integer() | nil,
          seed: String.t() | nil,
          step: term(),
          details: term()
        }

  @impl true
  def message(%__MODULE__{} = error) do
    [
      "quint replay failed: #{inspect(error.reason)}",
      trace_message(error.trace_index, error.step_index),
      seed_message(error.seed),
      details_message(error.details)
    ]
    |> Enum.reject(&(&1 == ""))
    |> Enum.join("\n")
  end

  defp trace_message(nil, nil), do: ""
  defp trace_message(nil, step), do: "step: #{step}"
  defp trace_message(trace, nil), do: "trace: #{trace}"
  defp trace_message(trace, step), do: "trace: #{trace}, step: #{step}"

  defp seed_message(nil), do: ""
  defp seed_message(seed), do: "Reproduce this error with `QUINT_SEED=#{seed}`"

  defp details_message(%{diff: diff}), do: diff
  defp details_message(nil), do: ""
  defp details_message(details), do: inspect(details, pretty: true)
end
