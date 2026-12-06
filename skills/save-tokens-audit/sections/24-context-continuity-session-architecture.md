24. CONTEXT CONTINUITY & SESSION ARCHITECTURE
----------------------------------------------
Evaluate whether the project supports coherent AI-assisted work across session
boundaries and extended tasks. This section addresses token costs and quality
degradation that accumulate not within a single session, but across the
lifecycle of an AI-assisted project.

Persistent cross-session memory:
- Does the project maintain a structured memory store — a .context/ directory
  or equivalent — with files covering active task context, system patterns,
  technical decisions in progress, and current work state, readable by any AI
  agent or tool across session resets? This is distinct from CLAUDE.md (which
  stores rules that do not change session to session) and from git history
  (which records what changed, not why, or what is currently in progress).
  Persistent memory answers the question an agent asks at the start of every
  session: "what was I doing and what decisions have already been made?" Without
  it, each session begins with re-derivation of context that was already paid
  for in a prior session.
- Is the memory store updated as a deliberate step at the end of each
  significant work session, or is it allowed to drift and become stale?

Environment and tooling friction log:
- Does the project, or the developer's own tooling setup, maintain a running
  log of environment and tooling friction — a shell quirk, a CLI flag that
  behaved unexpectedly, a library or platform gotcha — distinct from the
  task-state memory described above? Task memory answers "what was I doing
  and what has been decided"; this answers "what already cost real time once,
  that a fresh session would otherwise pay for again." The fix for this class
  of problem is typically one line; finding it the first time rarely is.
- Is the log actually consulted when tooling fails in an unfamiliar way,
  before the agent re-derives a fix from scratch, or does it only accumulate
  writes that nobody reads back?
- Are entries scoped correctly — friction that could recur in any project
  recorded somewhere shared across projects, and friction specific to this
  project's own domain logic recorded in this project's own documentation
  instead? A log that mixes the two stops being useful to read, because
  neither kind of entry is where a later search for it will look.

Context compaction fidelity:
- When long conversations are compacted or summarised — automatically by the
  tool or manually — is there a check that critical domain details survive the
  compaction? Specifically: non-obvious constraints, rationale for specific
  implementation decisions, known workarounds, and in-progress task state.
  Aggressive compaction that reduces token count but discards subtle context
  produces incorrect work in subsequent sessions that appears correct until
  tested. The risk is proportional to task complexity and session length.

Structured feature specifications:
- Before AI-assisted implementation of a non-trivial feature, is a versioned
  specification document produced that captures: the feature's intent, the
  specific files to be modified, known constraints and edge cases, validation
  criteria, and the definition of done? These documents — sometimes called
  Product Requirements Prompts (PRPs) or implementation briefs — serve two
  purposes: they front-load the clarification work that would otherwise happen
  mid-implementation (consuming correction tokens), and they create an auditable
  record of what was intended versus what was built. A well-scoped specification
  document reduces first-attempt failure rates by narrowing the problem space
  before the agent starts. Evaluate whether this practice exists, whether
  specifications are versioned alongside the code they govern, and whether they
  are referenced during implementation rather than discarded after kickoff.
