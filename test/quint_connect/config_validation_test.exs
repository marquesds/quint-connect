defmodule QuintConnect.ConfigValidationTest do
  use ExUnit.Case, async: true

  alias QuintConnect.Config

  test "rejects no_invariant together with invariant flags" do
    config = %Config{no_invariant: true, invariant: "safe"}

    assert {:error, {:invalid_config, :no_invariant_with_invariants}} = Config.validate(config)
  end

  test "rejects search_observations with explicit observation" do
    config = %Config{search_observations: true, observations: ["seen"]}

    assert {:error, {:invalid_config, :search_observations_with_observation}} =
             Config.validate(config)
  end

  test "rejects veil mbt with proof-oriented modes" do
    config = %Config{backend: "veil", mbt: true, symbolic: true}

    assert {:error, {:invalid_config, :veil_mbt_with_proof_modes}} = Config.validate(config)
  end
end
