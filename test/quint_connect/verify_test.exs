defmodule QuintConnect.VerifyTest do
  use ExUnit.Case, async: false

  alias QuintConnect.{Config, QuintCLI}

  describe "QuintCLI.argv/4" do
    test "builds verify argv with current Quint flags" do
      config = %Config{
        backend: "apalache",
        invariant: "safe",
        temporal: "eventuallyDone",
        invariants: ["A", "B"],
        inductive_invariant: "TypeOK",
        max_steps: 5,
        random_transitions: true,
        apalache_config: "apalache.json",
        apalache_version: "0.56.1",
        server_endpoint: "localhost:8823",
        tlc_config: "tlc.json"
      }

      argv = QuintCLI.argv("spec.qnt", nil, config, mode: :verify)

      assert argv == [
               "verify",
               "spec.qnt",
               "--verbosity",
               "0",
               "--init",
               "init",
               "--step",
               "step",
               "--max-steps",
               "5",
               "--backend",
               "apalache",
               "--invariant",
               "safe",
               "--temporal",
               "eventuallyDone",
               "--invariants",
               "A",
               "B",
               "--inductive-invariant",
               "TypeOK",
               "--random-transitions",
               "--apalache-config",
               "apalache.json",
               "--apalache-version",
               "0.56.1",
               "--server-endpoint",
               "localhost:8823",
               "--tlc-config",
               "tlc.json"
             ]
    end
  end

  describe "QuintConnect.Case.run_quint/3" do
    test "passes when verify exits successfully" do
      config = %Config{quint_executable: fake_quint!(0)}
      opts = [spec: "priv/examples/counter.qnt", config: config]

      assert :ok = QuintConnect.Case.run_quint(:verify, opts)
    end

    test "returns CLI output when verify fails" do
      config = %Config{quint_executable: fake_quint!(1)}
      opts = [spec: "priv/examples/counter.qnt", config: config]

      assert {:error, {:quint_failed, 1, output}} = QuintConnect.Case.run_quint(:verify, opts)
      assert output =~ "fake verify"
    end

    test "merges explicit config with verify options" do
      config = %Config{quint_executable: fake_quint!(1)}
      opts = [spec: "priv/examples/counter.qnt", config: config, invariant: "safe"]

      assert {:error, {:quint_failed, 1, output}} = QuintConnect.Case.run_quint(:verify, opts)
      assert output =~ "--invariant safe"
    end
  end

  defp fake_quint!(status) do
    path = Path.join(System.tmp_dir!(), "fake_verify_#{System.unique_integer([:positive])}.sh")
    File.write!(path, fake_quint_script(status))
    File.chmod!(path, 0o755)
    path
  end

  defp fake_quint_script(status) do
    """
    #!/bin/sh
    printf 'fake verify %s\\n' "$*"
    exit #{status}
    """
  end
end
