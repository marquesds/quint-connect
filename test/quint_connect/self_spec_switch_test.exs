defmodule QuintConnect.SelfSpecSwitchTest.Driver do
  @behaviour QuintConnect.Driver
  @behaviour QuintConnect.State

  import QuintConnect.Step.Switch

  alias QuintConnect.Step

  @initial %{
    "actionName" => "init",
    "requiredAmount" => 0,
    "optionalAmount" => 0,
    "optionalPresent" => false,
    "defaultAction" => "",
    "missingRequired" => false
  }

  def init(_opts), do: {:ok, @initial}
  def step(_impl, %Step{action_taken: "init"}), do: {:ok, @initial}
  def step(_impl, %Step{action_taken: action}), do: {:ok, run_case(action)}
  def from_implementation(impl), do: {:ok, impl}

  defp run_case("RequiredPick"), do: switch_step(fake_step("Required", %{"amount" => 7}))
  defp run_case("OptionalPresent"), do: switch_step(fake_step("Optional", %{"amount" => 9}))
  defp run_case("OptionalAbsent"), do: switch_step(fake_step("Optional", %{}))
  defp run_case("CatchAll"), do: switch_step(fake_step("Other", %{}))
  defp run_case("MissingRequired"), do: missing_required()

  defp missing_required do
    case switch_step(fake_step("Required", %{})) do
      {:error, {:missing_nondet, "amount"}} ->
        %{@initial | "actionName" => "Required", "missingRequired" => true}
    end
  end

  defp switch_step(step) do
    quint_switch step do
      "Required", [amount] -> required(amount)
      "Optional", [amount?] -> optional(amount?)
      _ -> unknown(step.action_taken)
    end
  end

  defp required(amount), do: %{@initial | "actionName" => "Required", "requiredAmount" => amount}
  defp optional(nil), do: %{@initial | "actionName" => "Optional"}

  defp optional(amount) do
    %{
      @initial
      | "actionName" => "Optional",
        "optionalAmount" => amount,
        "optionalPresent" => true
    }
  end

  defp unknown(action), do: %{@initial | "actionName" => "Other", "defaultAction" => action}
  defp fake_step(action, picks), do: %Step{action_taken: action, nondet_picks: picks}
end

defmodule QuintConnect.SelfSpecSwitchTest do
  use QuintConnect.Case, spec: "priv/specs/quint_connect_switch.qnt"

  @tag :quint
  quint_run("self-validates switch macro",
    driver: QuintConnect.SelfSpecSwitchTest.Driver,
    max_steps: 5,
    max_samples: 5,
    seed: "1"
  )
end
