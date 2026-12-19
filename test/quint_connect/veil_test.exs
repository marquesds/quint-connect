defmodule QuintConnect.VeilTest do
  use ExUnit.Case, async: false

  alias QuintConnect.Veil

  test "runs quint veil status via wrapper" do
    executable = fake_quint!()
    assert {:ok, %{exit_status: 0, stdout: output}} = Veil.status(quint_executable: executable)
    assert output =~ "veil status"
  end

  defp fake_quint! do
    path = Path.join(System.tmp_dir!(), "fake_veil_#{System.unique_integer([:positive])}.sh")

    File.write!(
      path,
      """
      #!/bin/sh
      printf '%s\\n' "$*"
      exit 0
      """
    )

    File.chmod!(path, 0o755)
    path
  end
end
