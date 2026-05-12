defmodule QuintConnect.Replay.Error do
  @moduledoc """
  Structured replay failure.
  """

  defexception [:reason, :step_index, :step, :details]

  @type t :: %__MODULE__{
          reason: term(),
          step_index: non_neg_integer() | nil,
          step: term(),
          details: term()
        }

  @impl true
  def message(%__MODULE__{} = error) do
    "quint replay failed: #{inspect(error.reason)}"
  end
end
