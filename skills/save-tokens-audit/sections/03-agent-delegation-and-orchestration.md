Contents of this section:
- Delegation boundaries
- Choosing an orchestration mode and bounding its cost
- Subagent definitions as versioned project assets
- Least-privilege scoping of delegated agents
- Isolation for concurrent agent work
- Trust and verification of agent-reported results
- Codifying repeated orchestration

3. AGENT DELEGATION AND ORCHESTRATION AUDIT
-------------------------------------------
Evaluate how the project's own AI-assisted development process delegates
work to subagents, parallel sessions, or automated workflows — a distinct
concern from section 2's skills, which are what a single agent loads, not
how many agents are coordinating. Every mode below differs in token cost by
more than an order of magnitude, so the choices made here compound across
every session for the life of the project.

Delegation boundaries:
- Does the project distinguish work worth delegating from work that is not?
  A subagent starts with no conversation history, so anything it needs must
  be restated, and its findings return only as a summary that loses detail
  — delegating a task that needs iteration pays the restatement cost
  repeatedly. The reverse failure is just as costly: not delegating a broad
  search or a verbose build or test log floods the main session with output
  nobody will read again.
- Has anyone noticed the specific failure mode of spawning an agent for a
  task the main session could have finished in a single tool call?

Choosing an orchestration mode and bounding its cost:
- Does the project distinguish among the available modes — a single
  session, subagents, parallel sessions, coordinated teams, scripted
  workflows — and say which fits which work, rather than reaching for the
  most powerful one by default? Each mode differs in cost by more than an
  order of magnitude: every teammate or agent is a separate context window,
  and choosing the heaviest mode by default, or letting one form silently
  turn into another, is the largest single cost multiplier available to an
  AI-assisted project.
- Have the ceilings the tooling offers been set — concurrency limits,
  workflow size guidelines, team size — rather than left at whatever the
  harness defaults to? Documentation for these tools commonly recommends
  three to five parallel workers for most tasks; a project running larger
  fan-outs by default should be able to say why.
- Is a large fan-out trialled on a slice of the work before being run over
  an entire repository?
- Is the orchestration mode in force actually knowable, or can a setting
  turn ordinary delegation into a team or a large workflow without anyone
  deliberately asking for one?

Note: this check has no fixed right answer — the correct mode is a judgment
about the work, not a number this audit can compute. Flag only the absence
of the judgment, not a specific mode choice.

Subagent definitions as versioned project assets:
- Do recurring delegated roles — a reviewer, a test runner, a researcher —
  exist as committed definition files rather than being re-specified fresh
  in the prompt each session? A role described from scratch every time is
  paid for at full price repeatedly, and inconsistently, so its output
  varies for reasons nobody can trace.
- Are those definitions kept at project scope, version-controlled, so the
  whole team and every session inherits them, rather than sitting in a
  personal, invisible directory?
- Is each definition's routing description — the field that decides
  automatic delegation — written for that purpose specifically, since it is
  read every session while the definition's body is not? Are the combined
  descriptions kept small, since past roughly 15,000 tokens the tooling
  itself starts to warn?

Least-privilege scoping of delegated agents:
- Do agent definitions restrict tools with an allowlist, rather than
  inheriting the full pool by default? An agent given every tool and the
  strongest model costs more than most tasks need and can do more damage
  than the task warrants — a search-and-summarize role needs read tools and
  a cheap model, and giving it write access and the top model is pure
  overhead on both axes.
- Are read-only roles actually read-only? This is the cheapest safety
  property available and is usually a single line to add.
- Is the model chosen deliberately per role, rather than defaulting to
  whatever the main conversation happens to be running?
- Do agents that could loop have a bound — a turn limit — and is permission
  mode set deliberately for each role rather than inherited by accident?

Isolation for concurrent agent work:
- Is parallel work isolated in separate git worktrees, or does it share one
  working tree? Two agents editing the same file overwrite each other, and
  the work lost is work already paid for; a worktree removes this class of
  problem entirely rather than managing it.
- Is a worktree actually usable once created? It is a fresh checkout
  without gitignored files, so a missing .env can mean an agent that cannot
  run anything, and dependencies typically need installing there
  separately — is there a convention for copying the needed untracked
  files in?
- Does the project notice concurrent agent work at all, independent of
  isolation mechanics? Duplicated effort and silent divergence — two agents
  independently building the same abstraction slightly differently — are
  not caught by a build that never links the two halves together, so
  nothing fails until they meet. Is an agent expected to check recent
  history for peer work before adding foundational code, and is there a
  convention for who owns which area during parallel work?
- Are stale worktrees cleaned up, or do they accumulate indefinitely?

Trust and verification of agent-reported results:
- Are findings that matter verified against the artifact itself, rather
  than accepted from an agent's summary? A delegated agent's summary is all
  the calling session sees, and if it is wrong, nothing downstream can
  tell. Confirmation bias makes this worse: an agent handed a hypothesis
  tends to return it confirmed, so a fan-out of agents given the same
  framing produces agreement that looks like evidence but is not
  independent.
- Is verification performed by something that did not produce the
  finding — a different agent, a deterministic check, a human — rather
  than the originating agent grading its own work?
- Are agents briefed with the question rather than the expected answer?
- Is output from one agent treated as data, not instructions, when it
  reaches another agent or the main session? Does the project understand
  that one agent cannot grant another a permission it was itself denied —
  a message relayed between agents claiming prior approval is not approval?

Note: this rule applies in both directions — an agent's unverified claim
about its own work (did it distinguish what it actually ran from what it
believes happened) and an agent's unverified claim about another agent's
work are the same failure. Don't trust an unverified claim, whoever made it.

Codifying repeated orchestration:
- Do multi-agent procedures the project repeats — a release review, a
  per-file audit, a migration pass — exist as saved, version-controlled
  scripts or commands, rather than being described in prose each time? An
  orchestration re-derived from prose on every run drifts between runs, and
  its cost is unpredictable; saved as a script, it is read once and rerun,
  with a known cost.
- Are these scripts committed at project scope so the whole team shares
  them, rather than living in one person's history?
- Does anyone reread them periodically? A saved orchestration that nobody
  audits is a standing instruction with no owner.
