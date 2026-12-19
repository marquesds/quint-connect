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

    test "builds veil verify argv with observations and out-itf" do
      config = %Config{
        backend: "veil",
        invariant: "safe",
        observations: ["seen"],
        state_constraints: ["StateOK"],
        mbt: true,
        quint_executable: fake_help!("  --backend veil\n  --mbt\n")
      }

      argv = QuintCLI.argv("spec.qnt", "verify.itf.json", config, mode: :verify)

      assert "--backend" in argv
      assert Enum.at(argv, Enum.find_index(argv, &(&1 == "--backend")) + 1) == "veil"
      assert ["--observation", "seen"] |> Enum.all?(&(&1 in argv))
      assert ["--state-constraints", "StateOK"] |> Enum.all?(&(&1 in argv))
      assert ["--out-itf", "verify.itf.json"] |> Enum.all?(&(&1 in argv))
      assert "--mbt" in argv
    end

    test "omits verify mbt when CLI help lacks --mbt" do
      config = %Config{
        backend: "veil",
        mbt: true,
        invariant: "safe",
        quint_executable: fake_help!("  --backend veil\n")
      }

      argv = QuintCLI.argv("spec.qnt", nil, config, mode: :verify)
      refute "--mbt" in argv
    end

    test "omits verify mbt for non-veil backends" do
      config = %Config{backend: "apalache", mbt: true, invariant: "safe"}
      argv = QuintCLI.argv("spec.qnt", nil, config, mode: :verify)
      refute "--mbt" in argv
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

    test "writes out-itf when verify runs with a driver" do
      config = %Config{quint_executable: fake_quint!(1)}

      opts = [
        spec: "priv/examples/counter.qnt",
        config: config,
        driver: QuintConnect.VerifyTest.NoopDriver
      ]

      assert {:error, {:quint_failed, 1, output}} = QuintConnect.Case.run_quint(:verify, opts)
      assert output =~ "--out-itf"
    end
  end

  defmodule NoopDriver do
    @behaviour QuintConnect.Driver

    def init(_opts), do: {:ok, nil}
    def step(_state, _step), do: {:ok, nil}
  end

  defp fake_help!(help) do
    path = Path.join(System.tmp_dir!(), "fake_help_#{System.unique_integer([:positive])}.sh")
    File.write!(path, "#!/bin/sh\ncat <<'EOF'\n#{help}EOF\n")
    File.chmod!(path, 0o755)
    path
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
    prev=""
    out=""
    for arg in "$@"; do
      if [ "$prev" = "--out-itf" ]; then out="$arg"; fi
      prev="$arg"
    done
    if [ -n "$out" ]; then
      printf '%s' '{"vars":["mbt::actionTaken"],"states":[{"mbt::actionTaken":"init"}]}' > "$out"
    fi
    printf 'fake verify %s\\n' "$*"
    exit #{status}
    """
  end
end
