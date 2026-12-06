Contents of this section:
- Agent identity and credential lifecycle hygiene
- Network mediation for agent-to-agent and agent-to-tool calls
- Agent registry and catalog governance
- Governance-as-code packaging across agents
- Human-in-the-loop escalation calibration
- Guardrail-layer precision and recall tuning
- Long-term agent memory governance
- Trace and telemetry data residency
- Agent trajectory evaluation
- Deterministic grounding checks versus LLM-judge cost
- Agent interoperability protocol versioning
- Provider-managed conversation state lock-in
- Agent runtime cost shape
- Checkpointing for triggered or scheduled agents

5. AGENT PLATFORM GOVERNANCE AUDIT
-----------------------------------
Evaluate a project that builds and operates an agent as part of its
product, not the coding agent used to build the project itself. These
checks apply once an agent is deployed with its own identity, network
access, memory, and evaluation surface — most projects will not yet have
all of these in place, and sections that are clearly inapplicable should be
skipped and the reason stated, per the audit's general rule.

Agent identity and credential lifecycle hygiene:
- Is there a documented process — not a manual step someone remembers — for
  revoking IAM bindings or credentials when an agent is deleted or
  redeployed? Deleting an agent does not revoke the bindings that
  referenced it; they become inactive grants that sit there until someone
  manually purges them, and redeploying "the same" agent under the same
  name commonly mints a new principal, silently orphaning the old bindings.
  Checking least-privilege only at launch misses the pile of stale,
  unrevoked grants that accumulates afterward — the actual attack surface
  months later.
- Does anything periodically diff principals with active bindings against
  agents actually deployed?
- Do audit logs capture both the agent's and the acting user's identity
  when an agent acts on someone's behalf, or only one?
- Does any agent still run on a long-lived key or a shared service account
  where a scoped, non-impersonable identity was available instead?

Network mediation for agent-to-agent and agent-to-tool calls:
- Do outbound tool, API, or MCP calls go directly from agent code, or
  through a mediating layer that enforces an allowlist? Most projects let
  an agent call whatever tool or endpoint its code references with nothing
  mediating the call; an agent that can be prompt-injected into calling an
  arbitrary external endpoint has no gate to stop it, and with no mediating
  layer there is also no single place to see that the traffic happened at
  all, let alone audit it.
- Does all agent network traffic land in one log, independent of what the
  agent itself chooses to report?
- Is a destination checked against a registry before a call is made, or is
  the URL simply hardcoded?
- Is inbound traffic to an agent held to the same standard as agent-to-
  agent traffic, or quietly weaker?

Agent registry and catalog governance:
- Is there one searchable inventory of every agent, tool, and MCP server,
  with an owner recorded against each? Without one, a team re-implements
  the same capability more than once, or worse, someone stands up a
  "shadow" agent that nobody owns, approved, or reviewed for security — a
  problem that appears as soon as more than one person is building agents
  with AI help.
- Is building something new preceded by a required check against that
  catalog for an existing equivalent?
- Can an unregistered agent reach production data or credentials at all?
- Is registry metadata — version, approval status — checked automatically
  before one agent is allowed to call another?

Governance-as-code packaging across agents:
- Is there one canonical, versioned source for cross-cutting agent
  policy — PII filtering, moderation rules, jailbreak checks — consumed by
  every agent, rather than equivalent logic hand-rolled inline per agent? A
  codebase with several agents that each implement their own copy of "the
  PII filter" accumulates drift the moment a rule needs to change, and the
  drift is in safety-critical logic, not a utility function.
- Does updating a policy require touching every consuming agent, or does it
  propagate from a single version bump?
- Is there one place to answer "which policy version is agent X running"
  for an audit?

Human-in-the-loop escalation calibration:
- Do tools or actions carry an explicit risk rating — read-only,
  reversible, irreversible — with different approval requirements per
  tier? A project without a deliberate escalation design picks one of two
  costly extremes: escalating so much that a human review queue becomes
  the bottleneck and burns reviewer time on trivially safe actions, or
  escalating so little that irreversible tool calls execute unsupervised
  and failures surface only after the damage is done.
- Does a numeric failure-threshold or anomaly trigger drive escalation,
  rather than escalation being ad hoc or absent entirely?
- Is the human-escalation rate itself tracked over time? A rising rate
  signals drifting task difficulty or a miscalibrated agent, and a rate
  that falls to zero on a system with irreversible actions available is
  itself a red flag.
- Is human feedback from an escalation fed back into evaluation data, or
  discarded after the human acts?

Guardrail-layer precision and recall tuning:
- Are guardrail classifiers — relevance, safety, PII — tracked with their
  own precision and recall metrics, separate from end-task accuracy? Each
  guardrail is typically its own model call layered around the main agent
  call; deployed once and never re-tuned, an over-aggressive threshold
  multiplies cost and latency across all traffic through false positives,
  while a too-loose one lets unsafe output through, and neither failure
  shows up in ordinary "does the agent work" testing.
- Is a labelled set of known-good and known-bad inputs used to tune
  thresholds, rather than thresholds set once from intuition?
- Is guardrail-layer token and latency cost measured separately from the
  primary agent call, so its overhead is visible in cost review?
- Is there a documented process to prevent threshold oscillation, where
  tuning one metric destabilises another?

Long-term agent memory governance:
- Do stored agent memories carry a TTL or expiration policy, or accumulate
  indefinitely? Persistent, cross-session memory fails in two distinct ways
  when unmanaged: an unbounded store that keeps retrieving and re-injecting
  stale context on every call, which is pure recurring token cost; and a
  genuine compliance risk, where a memory scoped to the wrong identity
  leaks across users or lands in the wrong data-residency region.
- Is memory retrieval scoped and isolated per identity, and has that
  isolation actually been tested rather than assumed?
- Is there a defined policy for what is worth remembering, or does the
  system persist everything by default?
- Does memory storage respect the same data-residency requirements as the
  underlying data it was built from?

Trace and telemetry data residency:
- Where are execution traces — prompts, tool arguments and results,
  outputs — stored, and is that location covered by the same
  data-retention requirements as the primary data? Agent observability
  naturally wants full spans for debugging, but that telemetry stream
  carries the same compliance exposure as the underlying conversations,
  and a project can end up non-compliant purely through its debug logs,
  because telemetry is treated as exempt from scrutiny by default.
- Is PII redacted from spans before storage, or only from user-facing
  output?
- If a vendor's hosted tracing dashboard is in use, has its retention
  policy actually been checked against the project's compliance
  obligations?

Agent trajectory evaluation:
- Does the test suite score the sequence and efficiency of tool calls an
  agent makes, not only its final output? An agentic system can reach a
  correct answer by a wasteful or fragile path — five sequential tool
  calls where one would do — and an eval harness that scores only the
  final response is blind to a regression that triples token cost and
  latency while the last line of output still looks right.
- Does any test inject a mocked tool failure or unexpected result to check
  that the agent degrades gracefully rather than looping or hallucinating a
  recovery?
- Can a CI gate fail a build when a trajectory becomes measurably less
  efficient — more calls, more tokens — even though the final answer is
  unchanged?
- Are eval cases versioned and rerun as regression tests, rather than
  checked once by hand?

Deterministic grounding checks versus LLM-judge cost:
- Are claims that reference verifiable structured data — an ID, a code, a
  filename, a number — checked with a deterministic string match against
  the source, in addition to or instead of an LLM judge? Checking
  hallucination and grounding purely with an LLM-as-judge costs a full
  model call per evaluation and is itself probabilistic, when a plain
  match against structured tool output is both more reliable and far
  cheaper at scale.
- Is judge-based evaluation reserved for genuinely subjective qualities —
  helpfulness, tone — rather than applied to everything by default?
- Is the token cost of judge-based evaluation at CI scale — tokens times
  runs times frequency — tracked anywhere at all?

Agent interoperability protocol versioning:
- Is the A2A or MCP protocol version each agent supports declared and
  checked at registration or deploy time, rather than assumed compatible?
  Once agents built in different frameworks call each other or a shared
  MCP server, the project has taken on a dependency surface that ordinary
  dependency audits do not see: the interop protocol version, which lives
  in no package manifest.
- Does a change to one agent's interface trigger a check for other agents
  or tools that depend on the old one before it ships?
- Is a fallback or error path defined for a call to an agent that does not
  support the expected protocol version?

Provider-managed conversation state lock-in:
- For any provider-managed stateful conversation feature in use, is it
  clear how replayed history is billed on each call? A provider API that
  stores and replays conversation history server-side is convenient, but
  creates opaque replay economics — it is not always clear whether
  replayed history is billed at full input-token rates on every subsequent
  turn, so a long-running stateful session can accumulate cost invisibly.
- Would conversation continuity survive a provider switch, or would it
  need to be reconstructed from the project's own logs? Continuity that
  lives entirely in the provider's storage is a portability lock-in, not
  just a cost question.
- Is there a cap or pruning policy on provider-side stored state, or does
  it grow unbounded for long sessions?

Agent runtime cost shape:
- Is scale-to-zero enabled for agents that do not need low-latency
  response, with the cold-start cost actually measured against the
  idle-compute savings rather than assumed? Scale-to-zero removes idle
  cost but adds cold-start latency, and the common fix — a keep-alive
  ping — quietly reintroduces the always-on cost the team was trying to
  avoid in the first place.
- Has a keep-alive ping's cost ever been compared to simply eating the
  cold start?
- Does every agent with persistent memory or session state actually use
  cross-session continuity, or is it enabled by default and unused? This
  carries its own storage and retrieval cost even when unused.
- Is sandboxed code-execution cost tracked separately from model-inference
  cost, so one does not hide inside the other in a bill review?

Checkpointing for triggered or scheduled agents:
- Does a triggered agent's partial failure resume from the failure point,
  or does it rerun the entire workflow from scratch on the next trigger? A
  workflow triggered on a schedule or webhook that reruns from the top
  after a partial failure pays the full token cost of every already-
  completed step again on every retry, and if the failure is systemic,
  this repeats indefinitely until someone notices.
- Is there alerting on repeated failures of the same triggered workflow,
  rather than silent indefinite retry?
- Are connector or auth tokens the triggered agent depends on monitored
  for expiry, rather than surfacing only when something external notices
  the agent has stopped working?
