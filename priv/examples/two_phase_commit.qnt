module two_phase_commit {
  type Role = Coordinator | Participant
  type Stage = Working | Prepared | Committed | Aborted

  type Proc = { role: Role, stage: Stage }
  type ActionTaken =
    | Init
    | SpontaneouslyPrepares({ node: str })
    | SpontaneouslyAborts({ node: str })
    | AbortsAsInstructed({ node: str })
    | CommitsAsInstructed({ node: str })
    | DecidesOnCommit({ node: str })
    | DecidesOnAbort({ node: str })

  var system: str -> Proc
  var actionTaken: ActionTaken

  pure val COORDINATOR = "c"
  pure val PARTICIPANTS = Set("p1", "p2")
  pure val NODES = PARTICIPANTS.union(Set(COORDINATOR))

  pure def initial(node: str): Proc = {
    role: if (node == COORDINATOR) Coordinator else Participant,
    stage: Working,
  }

  def stage(node: str): Stage = system.get(node).stage

  action init = all {
    system' = NODES.mapBy(node => initial(node)),
    actionTaken' = Init,
  }

  action prepare(node) = all {
    PARTICIPANTS.contains(node),
    stage(node) == Working,
    system' = system.setBy(node, proc => { ...proc, stage: Prepared }),
    actionTaken' = SpontaneouslyPrepares({ node: node }),
  }

  action abort_spontaneously(node) = all {
    PARTICIPANTS.contains(node),
    stage(node) == Working,
    system' = system.setBy(node, proc => { ...proc, stage: Aborted }),
    actionTaken' = SpontaneouslyAborts({ node: node }),
  }

  action decide_commit = all {
    stage(COORDINATOR) == Working,
    PARTICIPANTS.forall(node => stage(node) == Prepared),
    system' = system.setBy(COORDINATOR, proc => { ...proc, stage: Committed }),
    actionTaken' = DecidesOnCommit({ node: COORDINATOR }),
  }

  action decide_abort = all {
    stage(COORDINATOR) == Working,
    system' = system.setBy(COORDINATOR, proc => { ...proc, stage: Aborted }),
    actionTaken' = DecidesOnAbort({ node: COORDINATOR }),
  }

  action commit_as_instructed(node) = all {
    PARTICIPANTS.contains(node),
    stage(COORDINATOR) == Committed,
    stage(node) == Prepared,
    system' = system.setBy(node, proc => { ...proc, stage: Committed }),
    actionTaken' = CommitsAsInstructed({ node: node }),
  }

  action abort_as_instructed(node) = all {
    PARTICIPANTS.contains(node),
    stage(COORDINATOR) == Aborted,
    stage(node) != Committed,
    system' = system.setBy(node, proc => { ...proc, stage: Aborted }),
    actionTaken' = AbortsAsInstructed({ node: node }),
  }

  action spontaneously_prepares = nondet node = PARTICIPANTS.oneOf() prepare(node)
  action spontaneously_aborts = nondet node = PARTICIPANTS.oneOf() abort_spontaneously(node)
  action commits_as_instructed = nondet node = PARTICIPANTS.oneOf() commit_as_instructed(node)
  action aborts_as_instructed = nondet node = PARTICIPANTS.oneOf() abort_as_instructed(node)
  action decides_on_commit = decide_commit
  action decides_on_abort = decide_abort

  action step = any {
    spontaneously_prepares,
    spontaneously_aborts,
    decides_on_commit,
    decides_on_abort,
    commits_as_instructed,
    aborts_as_instructed,
  }

  val consistency = not(PARTICIPANTS.exists(a => {
    PARTICIPANTS.exists(b => stage(a) == Committed and stage(b) == Aborted)
  }))

  run commitTest = init
    .then(prepare("p1"))
    .then(prepare("p2"))
    .then(decide_commit)
    .then(commit_as_instructed("p1"))
    .then(commit_as_instructed("p2"))
    .expect(PARTICIPANTS.forall(node => stage(node) == Committed))
}
