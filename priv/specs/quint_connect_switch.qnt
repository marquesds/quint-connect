module quint_connect_switch {
  var actionName: str
  var requiredAmount: int
  var optionalAmount: int
  var optionalPresent: bool
  var defaultAction: str
  var missingRequired: bool

  action init = all {
    actionName' = "init",
    requiredAmount' = 0,
    optionalAmount' = 0,
    optionalPresent' = false,
    defaultAction' = "",
    missingRequired' = false,
  }

  action RequiredPick = all {
    actionName' = "Required",
    requiredAmount' = 7,
    optionalAmount' = 0,
    optionalPresent' = false,
    defaultAction' = "",
    missingRequired' = false,
  }

  action OptionalPresent = all {
    actionName' = "Optional",
    requiredAmount' = 0,
    optionalAmount' = 9,
    optionalPresent' = true,
    defaultAction' = "",
    missingRequired' = false,
  }

  action OptionalAbsent = all {
    actionName' = "Optional",
    requiredAmount' = 0,
    optionalAmount' = 0,
    optionalPresent' = false,
    defaultAction' = "",
    missingRequired' = false,
  }

  action CatchAll = all {
    actionName' = "Other",
    requiredAmount' = 0,
    optionalAmount' = 0,
    optionalPresent' = false,
    defaultAction' = "Other",
    missingRequired' = false,
  }

  action MissingRequired = all {
    actionName' = "Required",
    requiredAmount' = 0,
    optionalAmount' = 0,
    optionalPresent' = false,
    defaultAction' = "",
    missingRequired' = true,
  }

  action step = any {
    RequiredPick,
    OptionalPresent,
    OptionalAbsent,
    CatchAll,
    MissingRequired,
  }
}
