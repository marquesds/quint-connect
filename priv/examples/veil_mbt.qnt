module veil_mbt {
  var n: int

  action init = n' = 0
  action step = n' = (n + 1) % 4

  invariant belowFour = n < 4
  invariant belowThree = n < 3
}
