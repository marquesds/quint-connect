defmodule QuintConnect.SelfSpecVerifyReplayTest.Driver do
  @behaviour QuintConnect.Driver
  @behaviour QuintConnect.State

  alias QuintConnect.{Config, Step}

  def init(_opts), do: {:ok, initial()}
  def step(_impl, %Step{action_taken: "init"}), do: {:ok, initial()}

  def step(_impl, %Step{action_taken: action}) do
    {:ok, run_case(action)}
  end

  def from_implementation(impl), do: {:ok, impl}

  defp initial do
    %{
      "hasDriver" => false,
      "writeItf" => false,
      "hasMbt" => false,
      "replayed" => false,
      "exitOk" => true,
      "outcome" => "init"
    }
  end

  defp run_case("VerifyNoDriver"), do: observe(false, 0, false)
  defp run_case("VerifyDriverNoMbt"), do: observe(true, 0, false)
  defp run_case("VerifyDriverMbtOk"), do: observe(true, 0, true)
  defp run_case("VerifyFailAfterReplay"), do: observe(true, 1, true)

  defp observe(has_driver, status, mbt) do
    Process.put(:replayed, false)
    executable = fake_quint!(status, mbt)
    opts = verify_opts(executable, has_driver)
    result = QuintConnect.Case.run_quint(:verify, opts)
    outcome_state(has_driver, status, mbt, result)
  end

  defp verify_opts(executable, false) do
    [spec: "priv/examples/counter.qnt", config: %Config{quint_executable: executable}]
  end

  defp verify_opts(executable, true) do
    [
      spec: "priv/examples/counter.qnt",
      config: %Config{quint_executable: executable},
      driver: QuintConnect.SelfSpecVerifyReplayTest.ReplayDriver
    ]
  end

  defp outcome_state(has_driver, status, mbt, result) do
    %{
      "hasDriver" => has_driver,
      "writeItf" => has_driver,
      "hasMbt" => mbt,
      "replayed" => Process.get(:replayed, false),
      "exitOk" => status == 0,
      "outcome" => outcome(result)
    }
  end

  defp outcome(:ok), do: "ok"
  defp outcome({:error, {:quint_failed, _, _}}), do: "quint_failed"
  defp outcome({:error, _}), do: "error"

  defp fake_quint!(status, mbt) do
    path = Path.join(System.tmp_dir!(), "fake_replay_#{System.unique_integer([:positive])}.sh")
    File.write!(path, fake_script(status, mbt))
    File.chmod!(path, 0o755)
    path
  end

  defp fake_script(status, mbt) do
    vars = if mbt, do: ~s(["mbt::actionTaken"]), else: ~s(["counter"])
    state = if mbt, do: ~s({"mbt::actionTaken":"init"}), else: ~s({"counter":0})

    """
    #!/bin/sh
    prev=""
    out=""
    for arg in "$@"; do
      if [ "$prev" = "--out-itf" ]; then out="$arg"; fi
      prev="$arg"
    done
    if [ -n "$out" ]; then
      printf '%s' '{"vars":#{vars},"states":[#{state}]}' > "$out"
    fi
    exit #{status}
    """
  end
end

defmodule QuintConnect.SelfSpecVerifyReplayTest.ReplayDriver do
  @behaviour QuintConnect.Driver

  def init(_opts), do: {:ok, nil}

  def step(_impl, _step) do
    Process.put(:replayed, true)
    {:ok, nil}
  end
end

defmodule QuintConnect.SelfSpecVerifyReplayTest do
  use QuintConnect.Case, spec: "priv/specs/quint_connect_verify_replay.qnt"

  @driver QuintConnect.SelfSpecVerifyReplayTest.Driver

  @tag :quint
  quint_run("verify without driver skips replay",
    driver: @driver,
    step_action: "VerifyNoDriver",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )

  @tag :quint
  quint_run("verify driver skips traces without mbt",
    driver: @driver,
    step_action: "VerifyDriverNoMbt",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )

  @tag :quint
  quint_run("verify driver replays mbt traces",
    driver: @driver,
    step_action: "VerifyDriverMbtOk",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )

  @tag :quint
  quint_run("verify failure after mbt replay",
    driver: @driver,
    step_action: "VerifyFailAfterReplay",
    max_steps: 1,
    max_samples: 1,
    seed: "1"
  )
end
