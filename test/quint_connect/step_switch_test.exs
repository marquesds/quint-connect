defmodule QuintConnect.StepSwitchTest do
  use ExUnit.Case, async: true

  import QuintConnect.Step.Switch

  alias QuintConnect.Step

  test "dispatches actions with required and optional picks" do
    assert {:ok, {:required, 7}} = dispatch(step("Required", %{"amount" => 7}))
    assert {:ok, {:optional, 9}} = dispatch(step("Optional", %{"amount" => 9}))
    assert {:ok, {:optional, nil}} = dispatch(step("Optional", %{}))
  end

  test "supports catch-all and default unimplemented actions" do
    assert {:ok, {:unknown, "Other"}} = dispatch(step("Other", %{}))
    assert {:error, {:unimplemented_action, "Other"}} = dispatch_without_catch(step("Other", %{}))
  end

  test "returns missing nondet errors for required picks" do
    assert {:error, {:missing_nondet, "amount"}} = dispatch_without_catch(step("Required", %{}))
  end

  defp dispatch(step) do
    quint_switch step do
      "Required", [amount] -> {:ok, {:required, amount}}
      "Optional", [amount?] -> {:ok, {:optional, amount?}}
      _ -> {:ok, {:unknown, step.action_taken}}
    end
  end

  defp dispatch_without_catch(step) do
    quint_switch step do
      "Required", [amount] -> {:ok, amount}
    end
  end

  defp step(action, picks), do: %Step{action_taken: action, nondet_picks: picks}
end
