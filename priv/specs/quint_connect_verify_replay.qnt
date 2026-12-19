module quint_connect_verify_replay {
  var hasDriver: bool
  var writeItf: bool
  var hasMbt: bool
  var replayed: bool
  var exitOk: bool
  var outcome: str

  action init = all {
    hasDriver' = false,
    writeItf' = false,
    hasMbt' = false,
    replayed' = false,
    exitOk' = true,
    outcome' = "init",
  }

  action VerifyNoDriver = all {
    hasDriver' = false,
    writeItf' = false,
    hasMbt' = false,
    replayed' = false,
    exitOk' = true,
    outcome' = "ok",
  }

  action VerifyDriverNoMbt = all {
    hasDriver' = true,
    writeItf' = true,
    hasMbt' = false,
    replayed' = false,
    exitOk' = true,
    outcome' = "ok",
  }

  action VerifyDriverMbtOk = all {
    hasDriver' = true,
    writeItf' = true,
    hasMbt' = true,
    replayed' = true,
    exitOk' = true,
    outcome' = "ok",
  }

  action VerifyFailAfterReplay = all {
    hasDriver' = true,
    writeItf' = true,
    hasMbt' = true,
    replayed' = true,
    exitOk' = false,
    outcome' = "quint_failed",
  }
}
