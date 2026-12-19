module quint_connect_verify_cli {
  var command: str
  var backendValue: str
  var invariantValue: str
  var hasNoInvariant: bool
  var observationValue: str
  var searchObservations: bool
  var stateConstraintsValue: str
  var proofsPath: str
  var trustSmt: bool
  var synthesizeInvariant: str
  var symbolic: bool
  var hasMbt: bool
  var outItf: str
  var argCount: int

  action init = all {
    command' = "init",
    backendValue' = "",
    invariantValue' = "",
    hasNoInvariant' = false,
    observationValue' = "",
    searchObservations' = false,
    stateConstraintsValue' = "",
    proofsPath' = "",
    trustSmt' = false,
    synthesizeInvariant' = "",
    symbolic' = false,
    hasMbt' = false,
    outItf' = "",
    argCount' = 0,
  }

  action VerifyVeilArgv = all {
    command' = "verify",
    backendValue' = "veil",
    invariantValue' = "safe",
    hasNoInvariant' = false,
    observationValue' = "seen",
    searchObservations' = false,
    stateConstraintsValue' = "StateOK",
    proofsPath' = "",
    trustSmt' = false,
    synthesizeInvariant' = "",
    symbolic' = false,
    hasMbt' = true,
    outItf' = "verify.itf.json",
    argCount' = 19,
  }

  action VerifyVeilNoMbtArgv = all {
    command' = "verify",
    backendValue' = "veil",
    invariantValue' = "safe",
    hasNoInvariant' = false,
    observationValue' = "seen",
    searchObservations' = false,
    stateConstraintsValue' = "StateOK",
    proofsPath' = "",
    trustSmt' = false,
    synthesizeInvariant' = "",
    symbolic' = false,
    hasMbt' = false,
    outItf' = "verify.itf.json",
    argCount' = 18,
  }

  action VerifySearchObservationsArgv = all {
    command' = "verify",
    backendValue' = "veil",
    invariantValue' = "",
    hasNoInvariant' = false,
    observationValue' = "",
    searchObservations' = true,
    stateConstraintsValue' = "",
    proofsPath' = "",
    trustSmt' = false,
    synthesizeInvariant' = "",
    symbolic' = false,
    hasMbt' = false,
    outItf' = "",
    argCount' = 11,
  }

  action VerifyNoInvariantArgv = all {
    command' = "verify",
    backendValue' = "",
    invariantValue' = "",
    hasNoInvariant' = true,
    observationValue' = "",
    searchObservations' = false,
    stateConstraintsValue' = "",
    proofsPath' = "",
    trustSmt' = false,
    synthesizeInvariant' = "",
    symbolic' = false,
    hasMbt' = false,
    outItf' = "",
    argCount' = 9,
  }

  action VerifyProofsArgv = all {
    command' = "verify",
    backendValue' = "veil",
    invariantValue' = "",
    hasNoInvariant' = false,
    observationValue' = "",
    searchObservations' = false,
    stateConstraintsValue' = "",
    proofsPath' = "proofs.lean",
    trustSmt' = true,
    synthesizeInvariant' = "",
    symbolic' = false,
    hasMbt' = false,
    outItf' = "",
    argCount' = 13,
  }

  action VerifySynthesizeArgv = all {
    command' = "verify",
    backendValue' = "veil",
    invariantValue' = "",
    hasNoInvariant' = false,
    observationValue' = "",
    searchObservations' = false,
    stateConstraintsValue' = "",
    proofsPath' = "",
    trustSmt' = false,
    synthesizeInvariant' = "Inv",
    symbolic' = false,
    hasMbt' = false,
    outItf' = "",
    argCount' = 12,
  }

  action VerifySymbolicArgv = all {
    command' = "verify",
    backendValue' = "veil",
    invariantValue' = "",
    hasNoInvariant' = false,
    observationValue' = "",
    searchObservations' = false,
    stateConstraintsValue' = "",
    proofsPath' = "",
    trustSmt' = false,
    synthesizeInvariant' = "",
    symbolic' = true,
    hasMbt' = false,
    outItf' = "",
    argCount' = 11,
  }

  action VerifyApalacheNoMbtArgv = all {
    command' = "verify",
    backendValue' = "apalache",
    invariantValue' = "safe",
    hasNoInvariant' = false,
    observationValue' = "",
    searchObservations' = false,
    stateConstraintsValue' = "",
    proofsPath' = "",
    trustSmt' = false,
    synthesizeInvariant' = "",
    symbolic' = false,
    hasMbt' = false,
    outItf' = "",
    argCount' = 12,
  }
}
