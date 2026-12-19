module quint_connect_cli {
  var command: str
  var specPath: str
  var seedValue: str
  var maxSamples: int
  var nTraces: int
  var outItf: str
  var hasMbt: bool
  var verbosity: str
  var initAction: str
  var stepAction: str
  var maxSteps: int
  var matchPattern: str
  var backendValue: str
  var nThreads: int
  var invariantValue: str
  var invariantsValue: str
  var witnessesValue: str
  var hideValue: str
  var hasNoInvariant: bool
  var observationValue: str
  var argCount: int

  action init = all {
    command' = "init",
    specPath' = "",
    seedValue' = "",
    maxSamples' = 0,
    nTraces' = 0,
    outItf' = "",
    hasMbt' = false,
    verbosity' = "",
    initAction' = "",
    stepAction' = "",
    maxSteps' = 0,
    matchPattern' = "",
    backendValue' = "",
    nThreads' = 0,
    invariantValue' = "",
    invariantsValue' = "",
    witnessesValue' = "",
    hideValue' = "",
    hasNoInvariant' = false,
    observationValue' = "",
    argCount' = 0,
  }

  action RunArgv = all {
    command' = "run",
    specPath' = "spec.qnt",
    seedValue' = "1",
    maxSamples' = 3,
    nTraces' = 3,
    outItf' = "run_{seq}.itf.json",
    hasMbt' = true,
    verbosity' = "0",
    initAction' = "init",
    stepAction' = "step",
    maxSteps' = 7,
    matchPattern' = "",
    backendValue' = "",
    nThreads' = 0,
    invariantValue' = "",
    invariantsValue' = "",
    witnessesValue' = "",
    hideValue' = "",
    hasNoInvariant' = false,
    observationValue' = "",
    argCount' = 19,
  }

  action TestArgv = all {
    command' = "test",
    specPath' = "spec.qnt",
    seedValue' = "1",
    maxSamples' = 2,
    nTraces' = 0,
    outItf' = "test_{seq}.itf.json",
    hasMbt' = false,
    verbosity' = "0",
    initAction' = "",
    stepAction' = "",
    maxSteps' = 0,
    matchPattern' = "^happy$",
    backendValue' = "",
    nThreads' = 0,
    invariantValue' = "",
    invariantsValue' = "",
    witnessesValue' = "",
    hideValue' = "",
    hasNoInvariant' = false,
    observationValue' = "",
    argCount' = 12,
  }

  action RunAdvancedArgv = all {
    command' = "run",
    specPath' = "spec.qnt",
    seedValue' = "1",
    maxSamples' = 3,
    nTraces' = 3,
    outItf' = "run_{seq}.itf.json",
    hasMbt' = true,
    verbosity' = "0",
    initAction' = "init",
    stepAction' = "step",
    maxSteps' = 0,
    matchPattern' = "",
    backendValue' = "typescript",
    nThreads' = 4,
    invariantValue' = "safe",
    invariantsValue' = "A,B",
    witnessesValue' = "W",
    hideValue' = "secret,tmp",
    hasNoInvariant' = false,
    observationValue' = "",
    argCount' = 31,
  }

  action RunObservationArgv = all {
    command' = "run",
    specPath' = "spec.qnt",
    seedValue' = "1",
    maxSamples' = 2,
    nTraces' = 2,
    outItf' = "run_{seq}.itf.json",
    hasMbt' = true,
    verbosity' = "0",
    initAction' = "init",
    stepAction' = "step",
    maxSteps' = 0,
    matchPattern' = "",
    backendValue' = "",
    nThreads' = 0,
    invariantValue' = "",
    invariantsValue' = "",
    witnessesValue' = "",
    hideValue' = "",
    hasNoInvariant' = true,
    observationValue' = "aliceRich",
    argCount' = 20,
  }

  action TestBackendArgv = all {
    command' = "test",
    specPath' = "spec.qnt",
    seedValue' = "1",
    maxSamples' = 2,
    nTraces' = 0,
    outItf' = "test_{seq}.itf.json",
    hasMbt' = false,
    verbosity' = "0",
    initAction' = "",
    stepAction' = "",
    maxSteps' = 0,
    matchPattern' = "^happy$",
    backendValue' = "typescript",
    nThreads' = 0,
    invariantValue' = "",
    invariantsValue' = "",
    witnessesValue' = "",
    hideValue' = "",
    hasNoInvariant' = false,
    observationValue' = "",
    argCount' = 14,
  }
}
