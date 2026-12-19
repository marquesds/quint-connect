module quint_connect_config_validation {
  var ok: bool
  var reason: str

  action init = all {
    ok' = true,
    reason' = "",
  }

  action RejectNoInvariantWithInvariant = all {
    ok' = false,
    reason' = "no_invariant_with_invariants",
  }

  action RejectSearchWithObservation = all {
    ok' = false,
    reason' = "search_observations_with_observation",
  }

  action RejectVeilMbtWithSymbolic = all {
    ok' = false,
    reason' = "veil_mbt_with_proof_modes",
  }

  action AcceptVeilMbt = all {
    ok' = true,
    reason' = "",
  }
}
