defmodule QuintConnect.QuintIntegrationTest do
  use ExUnit.Case, async: false

  alias QuintConnect.{Config, Runner}

  @tag :quint
  test "runs the real Quint CLI when available" do
    if System.find_executable("quint") do
      config = %Config{max_samples: 1, max_steps: 2, seed: "1"}
      assert {:ok, result} = Runner.run("priv/examples/counter.qnt", config: config)
      assert result.exit_status == 0
      assert result.itf_paths != []
    end
  end
end
