defmodule QuintConnect.Examples.TwoPhaseCommitTest.Driver do
  @behaviour QuintConnect.Driver
  @behaviour QuintConnect.State

  import QuintConnect.Step.Switch

  alias QuintConnect.Config

  def init(_opts), do: {:ok, initial()}
  def config, do: %Config{state_path: ["system"], nondet_path: ["actionTaken"], mbt: false}
  def from_implementation(state), do: {:ok, state}

  def step(state, step) do
    quint_switch step do
      "Init" -> {:ok, initial()}
      "SpontaneouslyPrepares", [node] -> {:ok, set_stage(state, node, "Prepared")}
      "SpontaneouslyAborts", [node] -> {:ok, set_stage(state, node, "Aborted")}
      "AbortsAsInstructed", [node] -> {:ok, set_stage(state, node, "Aborted")}
      "CommitsAsInstructed", [node] -> {:ok, set_stage(state, node, "Committed")}
      "DecidesOnCommit", [node] -> {:ok, set_stage(state, node, "Committed")}
      "DecidesOnAbort", [node] -> {:ok, set_stage(state, node, "Aborted")}
    end
  end

  defp initial do
    %{
      "c" => proc("Coordinator", "Working"),
      "p1" => proc("Participant", "Working"),
      "p2" => proc("Participant", "Working")
    }
  end

  defp proc(role, stage), do: %{"role" => tag(role), "stage" => tag(stage)}
  defp tag(name), do: %{"tag" => name, "value" => {}}
  defp set_stage(state, node, stage), do: put_in(state, [node, "stage"], tag(stage))
end

defmodule QuintConnect.Examples.TwoPhaseCommitTest do
  use QuintConnect.Case, spec: "priv/examples/two_phase_commit.qnt"

  @tag :quint
  quint_run("two phase commit follows the Quint model",
    driver: QuintConnect.Examples.TwoPhaseCommitTest.Driver,
    max_samples: 2,
    max_steps: 6,
    mbt: false,
    seed: "1"
  )

  @tag :quint
  quint_test("two phase commit scripted commit",
    driver: QuintConnect.Examples.TwoPhaseCommitTest.Driver,
    test: "commitTest",
    mbt: false,
    seed: "1"
  )
end
