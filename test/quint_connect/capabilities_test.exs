defmodule QuintConnect.CapabilitiesTest do
  use ExUnit.Case, async: false

  alias QuintConnect.QuintCLI.Capabilities

  test "matches a whole flag token" do
    executable = fake_help!("  --mbt\n  --invariants\n")
    assert Capabilities.flag?(executable, :verify, "--mbt")
    assert Capabilities.flag?(executable, :verify, "--invariants")
  end

  test "does not treat --invariant as present when help only lists --invariants" do
    executable = fake_help!("  --invariants\n  --no-invariant\n")
    refute Capabilities.flag?(executable, :verify, "--invariant")
  end

  defp fake_help!(help) do
    path = Path.join(System.tmp_dir!(), "fake_caps_#{System.unique_integer([:positive])}.sh")
    File.write!(path, "#!/bin/sh\ncat <<'EOF'\n#{help}EOF\n")
    File.chmod!(path, 0o755)
    path
  end
end
