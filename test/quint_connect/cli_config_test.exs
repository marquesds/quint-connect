defmodule QuintConnect.CLIConfigTest do
  use ExUnit.Case, async: false

  alias QuintConnect.{Config, QuintCLI, Runner}

  describe "Config.default/0" do
    test "merges QUINT_VERBOSE and QUINT_SEED" do
      System.put_env("QUINT_VERBOSE", "2")
      System.put_env("QUINT_SEED", "42")
      on_exit(fn -> clear_env() end)

      config = Config.default()

      assert config.verbosity == "2"
      assert config.seed == "42"
    end
  end

  describe "QuintCLI.argv/4" do
    test "builds upstream-shaped run argv" do
      config = %Config{seed: "1", max_samples: 3, max_steps: 7}

      argv = QuintCLI.argv("spec.qnt", "run_{seq}.itf.json", config, mode: :run)

      assert argv == [
               "run",
               "spec.qnt",
               "--seed",
               "1",
               "--max-samples",
               "3",
               "--n-traces",
               "3",
               "--out-itf",
               "run_{seq}.itf.json",
               "--mbt",
               "--verbosity",
               "0",
               "--init",
               "init",
               "--step",
               "step",
               "--max-steps",
               "7"
             ]
    end

    test "builds upstream-shaped test argv" do
      config = %Config{seed: "1", test_name: "happy", max_samples: 2}

      argv = QuintCLI.argv("spec.qnt", "test_{seq}.itf.json", config, mode: :test)

      assert argv == [
               "test",
               "spec.qnt",
               "--seed",
               "1",
               "--match",
               "^happy$",
               "--max-samples",
               "2",
               "--out-itf",
               "test_{seq}.itf.json",
               "--verbosity",
               "0"
             ]
    end
  end

  describe "Runner.run/2" do
    test "returns error when spec file is missing" do
      missing = Path.join(System.tmp_dir!(), "missing_#{System.unique_integer()}.qnt")

      assert {:error, {:spec_not_found, path}} = Runner.run(missing)
      assert path == Path.expand(missing)
    end
  end

  defp clear_env do
    System.delete_env("QUINT_VERBOSE")
    System.delete_env("QUINT_SEED")
  end
end
