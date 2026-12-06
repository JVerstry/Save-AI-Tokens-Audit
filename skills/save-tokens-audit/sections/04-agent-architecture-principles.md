4. AGENT ARCHITECTURE PRINCIPLES AUDIT
--------------------------------------
Evaluate whether an agentic feature the project builds — not the coding
agent building the project, but an agent the project itself ships as part
of its product — was the right shape to build in the first place. This is a
design-time concern, distinct from section 5's governance of an agent
already in production.

Complexity justification — agent versus workflow versus single call:
- For each LLM-driven feature, was a simpler approach — a single augmented
  call with retrieval and in-context examples, or a fixed workflow — tried
  and measured before an open-ended autonomous agent loop was built?
  Agentic systems trade latency and cost for task performance, and that
  trade should be a measured decision, not a default: an agent's errors
  compound across many autonomous steps instead of surfacing once, the way
  a single call's error would.
- Does the decision to use an agent rest on a measured comparison, rather
  than an assumption that more autonomy is always better?
- Is the number of steps the task requires genuinely unpredictable in
  advance — the stated condition for needing agent-style autonomy — rather
  than a fixed pipeline dressed up as an agent?
- Was agent behaviour tested in a sandboxed environment with guardrails
  before being given autonomy in production?

Note: sharpens the Architecture Audit's general "is structural complexity
proportional to scope" question into the specific, citable case of agentic
complexity.

Workflow pattern selection before an open-ended agent loop:
- Was each agentic feature checked against the five standard workflow
  patterns — prompt chaining with checks between steps, routing to a
  specialised path, parallelization by splitting a task or running it
  multiple times for diversity, an orchestrator delegating to workers, or a
  generator checked by an evaluator in a loop — before an open-ended agent
  loop was chosen? A task with a genuinely fixed shape carries the
  compounding-error risk of autonomy without buying any of the flexibility
  that autonomy is for.
- Is a task that decomposes into fixed steps implemented as a workflow —
  deterministic control flow with LLM calls inside the steps — rather than
  as an agent renegotiating the same fixed steps on every run?
- Is the choice among patterns documented, so a later reviewer can tell why
  an agent, rather than a chain or a router, was used, instead of having to
  infer it from the code?

Note: complements the check above — that one asks whether the task should
be agentic at all; this one asks, if so, which known pattern fits before
defaulting to a fully open loop.

Framework abstraction risk:
- When an agent misbehaves, can the actual prompt and API call it sent be
  inspected directly, or does diagnosis require first reverse-engineering a
  framework's internal prompt construction? An agent framework that hides
  the actual prompts and API calls it constructs is convenient until
  something misbehaves, at which point the real problem cannot even be
  located until the framework's behaviour is understood.
- Was a framework adopted for a pattern simple enough to implement directly
  in a few lines against the raw API?
- Does anyone on the team actually understand what the framework does
  underneath its abstraction, or is its behaviour taken on faith?

Explicit agent planning-step transparency:
- Does the agent surface its plan or reasoning before or alongside an
  action with a real-world effect, rather than reporting only the action
  itself? An agent that reports only a final action gives a reviewer
  nothing to check before the action lands and nothing to debug afterward
  beyond an outcome that has already executed.
- Can a human or an automated check intervene on the plan before execution,
  for actions above some risk threshold?
- Is the planning trace available to diagnose a wrong action afterward, or
  only the already-executed outcome?

Note: distinct from the Trust and verification check in the Agent
Delegation and Orchestration Audit, which is a review discipline applied
after the fact. This is a design property — surfacing the plan as the agent
forms it, not verifying a claim once it has already acted.
