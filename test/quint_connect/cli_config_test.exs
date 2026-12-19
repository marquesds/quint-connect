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

    test "builds run argv with current Quint flags" do
      config = %Config{
        seed: "1",
        max_samples: 3,
        backend: "typescript",
        n_threads: 4,
        invariant: "safe",
        invariants: ["A", "B"],
        witnesses: ["W"],
        hide: ["secret", "tmp"]
      }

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
               "--backend",
               "typescript",
               "--n-threads",
               "4",
               "--invariant",
               "safe",
               "--invariants",
               "A",
               "B",
               "--witnesses",
               "W",
               "--hide",
               "secret",
               "tmp"
             ]
    end

    test "builds test argv with backend" do
      config = %Config{seed: "1", test_name: "happy", max_samples: 2, backend: "typescript"}

      argv = QuintCLI.argv("spec.qnt", "test_{seq}.itf.json", config, mode: :test)

      assert Enum.slice(argv, -2, 2) == ["--backend", "typescript"]
    end

    test "builds run argv with observation flags" do
      config = %Config{
        seed: "1",
        max_samples: 2,
        no_invariant: true,
        observations: ["aliceRich"]
      }

      argv = QuintCLI.argv("spec.qnt", "run_{seq}.itf.json", config, mode: :run)

      assert "--no-invariant" in argv
      assert ["--observation", "aliceRich"] |> Enum.all?(&(&1 in argv))
    end
  end

  describe "Runner.run/2" do
    test "returns error when spec file is missing" do
      missing = Path.join(System.tmp_dir!(), "missing_#{System.unique_integer()}.qnt")

      assert {:error, {:spec_not_found, path}} = Runner.run(missing)
      assert path == Path.expand(missing)
    end

    test "generates a seed when none is configured" do
      executable = fake_quint!()

      assert {:ok, result} =
               Runner.run("priv/examples/counter.qnt",
                 config: %Config{quint_executable: executable}
               )

      assert result.seed =~ ~r/^0x[0-9a-f]+$/
      assert result.stdout =~ "--seed #{result.seed}"
    end

    test "uses explicit seed before environment seed" do
      executable = fake_quint!()
      System.put_env("QUINT_SEED", "env-seed")
      on_exit(fn -> System.delete_env("QUINT_SEED") end)

      config = %Config{seed: "explicit", quint_executable: executable}

      assert {:ok, result} = Runner.run("priv/examples/counter.qnt", config: config)
      assert result.seed == "explicit"
      assert result.stdout =~ "--seed explicit"
    end
  end

  defp fake_quint! do
    path = Path.join(System.tmp_dir!(), "fake_quint_#{System.unique_integer([:positive])}.sh")
    File.write!(path, fake_quint_script())
    File.chmod!(path, 0o755)
    path
  end

  defp fake_quint_script do
    """
    #!/bin/sh
    prev=""
    out=""
    for arg in "$@"; do
      if [ "$prev" = "--out-itf" ]; then out="$arg"; fi
      prev="$arg"
    done
    out_file=$(printf '%s' "$out" | sed 's/{seq}/0/')
    printf '{"states":[]}' > "$out_file"
    printf '%s\\n' "$*"
    """
  end

  defp clear_env do
    System.delete_env("QUINT_VERBOSE")
    System.delete_env("QUINT_SEED")
  end
end
