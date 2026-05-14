defmodule QuintConnect.Examples.TicTacToeTest.Driver do
  @behaviour QuintConnect.Driver
  @behaviour QuintConnect.State

  import QuintConnect.Step.Switch

  def init(_opts), do: {:ok, new_game()}
  def from_implementation(state), do: {:ok, state}

  def step(state, step) do
    quint_switch step do
      init ->
        {:ok, new_game()}

      "MoveX", [corner?, coordinate?] ->
        {:ok, move(state, "X", corner? || coordinate? || {2, 2}, "O")}

      "MoveO", [coordinate] ->
        {:ok, move(state, "O", coordinate, "X")}

      stuttered ->
        {:ok, state}
    end
  end

  defp new_game, do: %{"board" => new_board(), "nextTurn" => player("X")}
  defp player(tag), do: %{"tag" => tag, "value" => {}}
  defp empty, do: %{"tag" => "Empty", "value" => {}}
  defp occupied(tag), do: %{"tag" => "Occupied", "value" => player(tag)}

  defp new_board do
    Map.new(1..3, fn row -> {row, Map.new(1..3, fn col -> {col, empty()} end)} end)
  end

  defp move(state, player, {row, col}, next_turn) do
    state
    |> put_in(["board", row, col], occupied(player))
    |> Map.put("nextTurn", player(next_turn))
  end
end

defmodule QuintConnect.Examples.TicTacToeTest do
  use QuintConnect.Case, spec: "priv/examples/tictactoe.qnt"

  @tag :quint
  quint_run("tictactoe follows the Quint model",
    driver: QuintConnect.Examples.TicTacToeTest.Driver,
    max_samples: 1,
    max_steps: 9,
    seed: "1"
  )
end
