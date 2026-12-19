module counter_props {
  var counter: int

  action init = all {
    counter' = 0,
  }

  action inc = all {
    nondet amount = Set(1).oneOf()
    counter' = counter + amount,
  }

  action step = inc

  val nonNegative = counter >= 0
  val reachedTwo = counter >= 2
}
