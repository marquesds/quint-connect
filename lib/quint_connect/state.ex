defmodule QuintConnect.State do
  @moduledoc """
  Behaviour for projecting implementation state into a form comparable to Quint ITF state.

  Drivers can implement this callback directly. Replay compares returned value
  with `QuintConnect.Step.state` after `state_path` slicing.
  """

  @doc """
  Extract comparable state from running implementation.
  """
  @callback from_implementation(impl_state :: term()) :: {:ok, term()} | {:error, term()}
end
