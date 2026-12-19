defmodule QuintConnect.Examples.VeilMbtDriver do
  @behaviour QuintConnect.Driver
  @behaviour QuintConnect.State

  alias QuintConnect.Step

  def init(_opts), do: {:ok, %{"n" => nil}}
  def step(_impl, %Step{action_taken: "init"}), do: {:ok, %{"n" => 0}}

  def step(impl, %Step{action_taken: "step"}) do
    {:ok, %{"n" => rem(impl["n"] + 1, 4)}}
  end

  def from_implementation(impl), do: {:ok, impl}
end

defmodule QuintConnect.Examples.VeilMbtTest do
  use QuintConnect.Case, spec: "priv/examples/veil_mbt.qnt"

  @tag :quint
  test "veil accepts belowFour on a finite counter" do
    if veil_verify?() do
      assert :ok = QuintConnect.Case.run_quint(:verify, veil_opts(invariant: "belowFour"))
    end
  end

  @tag :quint
  test "veil replays a belowThree counterexample when --mbt exists" do
    if veil_mbt?() do
      opts = veil_opts(driver: QuintConnect.Examples.VeilMbtDriver, invariant: "belowThree")
      assert {:error, {:quint_failed, 1, _output}} = QuintConnect.Case.run_quint(:verify, opts)
    end
  end

  defp veil_opts(extra) do
    [spec: quint_connect_spec(), backend: "veil", max_steps: 5, mbt: veil_mbt?()]
    |> Keyword.merge(extra)
  end

  defp veil_verify? do
    QuintConnect.QuintCLI.Capabilities.flag?("quint", :verify, "--backend") and veil_ready?()
  end

  defp veil_mbt? do
    veil_verify?() and QuintConnect.QuintCLI.Capabilities.flag?("quint", :verify, "--mbt")
  end

  defp veil_ready? do
    match?({:ok, %{exit_status: 0}}, QuintConnect.Veil.status())
  end
end
