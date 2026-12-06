Contents of this section:
- Skills architecture and extraction opportunity
- Skill trigger-description specificity
- Concise is key
- Freedom calibration to task fragility
- Reference-file navigability
- Evaluation-first skill development
- Embedded self-verification
- Explicit escalation conditions instead of guessing
- Script robustness
- Deterministic logic versus inference
- Tool and skill count budget
- Programmatic tool orchestration
- Agent-computer interface design and testing
- Skill supply-chain trust

2. AGENT SKILLS AUDIT
----------------------
Evaluate any on-demand-loaded, folder-based capability package the project's
AI configuration defines — skills, in the terminology used by Claude Code,
the OpenAI Agents SDK, and equivalent extensions elsewhere. A skill is a
distinct artifact from the root AI configuration file: it is supposed to
load only when relevant, so a failure in this section compounds per trigger
rather than per session, and a skill that fails silently produces confident
wrong output rather than an error anyone notices.

Skills architecture and extraction opportunity:
- Has the root configuration file been partitioned into two explicit categories:
  universal behavioral rules (which must load on every session) and task-specific
  procedural workflows (which should load only when that workflow is active)? A
  configuration file that has never been audited against this distinction is
  almost certainly loading task-specific content unconditionally, paying a
  per-session token cost for instructions that are irrelevant to the current
  task. The test: if a section describes how to perform a specific operation
  (video rendering, deployment, data migration, asset conversion), it is a skill
  candidate. If it describes how the agent should always behave regardless of
  task (scope control, ask-vs-proceed thresholds, testing gate), it must stay in
  the root configuration.
- Are task-specific procedural workflows extracted into skill files (e.g.
  .claude/skills/)? Enumerate the major procedural sections of the configuration
  file and evaluate whether each one is loaded unconditionally or on demand.
  Procedures that are triggered only occasionally — video pipeline, deployment
  checklist, data regeneration, repo history cleanup — should not be present in
  the root configuration at all.
- Is each skill's frontmatter description concise and high-signal — under 150
  characters, using domain-specific keywords that enable accurate semantic
  routing? A verbose description defeats the purpose of on-demand loading:
  the description is read every session to determine whether the skill is
  relevant, so its footprint must be smaller than the content it gates.
- Does each skill have a single, clearly bounded responsibility? A skill that
  covers rendering, publishing, thumbnail generation, and audio processing is a
  monolith that loads too broadly and is harder to maintain than four focused
  skills. Each skill should answer one specific "how do I perform X?" question.
  Flag any skill whose title requires an "and" to describe.
- Is reference and explanatory knowledge stored in linked documents (e.g.
  docs/) rather than embedded in skill files or the root configuration? A skill
  should describe a procedure and point to the relevant document for detailed
  knowledge — not embed the knowledge itself. Embedding knowledge in skills
  inflates their context footprint on every trigger. Check whether skills
  contain content that would be better expressed as: "read docs/X.md, then
  execute the following steps."
- Is there a duplication check across the three layers — root configuration,
  skills, and documentation? The same rule appearing in CLAUDE.md and in a
  skill file is both a maintenance burden and a source of inconsistency when
  one copy is updated and the other is not. Establish a single layer of truth
  for each content type: root configuration for behavioral rules, skills for
  procedures, docs for knowledge and rationale.
- Are implicit guardrails — behavioral rules that apply silently when working
  on a specific module or feature, not as user-invoked commands — implemented
  with the appropriate non-interactive flag (e.g. user-invocable: false)? Rules
  of this type should load automatically when their context is active, not
  require the user to remember a slash command. Their absence means either the
  rule is missing from scoped contexts or it is loaded unconditionally from the
  root configuration, neither of which is optimal.

Skill trigger-description specificity:
- Does a skill's description name the specific situation that should trigger
  it, not only the general category of what it does? A description that
  reads "generates reports" or similar can pass the length and single-
  responsibility checks above and still be too vague to disambiguate from a
  neighbouring skill — the router has nothing to distinguish them, and either
  the wrong skill fires or none does, and the agent falls back to reasoning
  the task out from scratch at full cost.
- Could two skills in the project plausibly match the same request? If so,
  were their descriptions revised to disambiguate, or left to compete?
- Has description quality actually been tested by checking which skill fires
  on a handful of realistic requests, rather than only read for length?

Concise is key:
- Does the skill body explain concepts the model already knows from
  training — what a common file format is, why a well-known library is a
  reasonable choice — rather than only the project-specific procedure? A
  worked comparison from Anthropic's own skill-authoring guidance shows the
  same instruction at roughly 150 tokens with such explanation included,
  against roughly 50 tokens with it removed — a threefold difference from
  content that added nothing.
- For a sampled paragraph, can it be deleted without changing the agent's
  behaviour? That is the test for whether it earned its token cost.
- Do sentences justify why a tool or library was chosen, when a bare
  recommendation would do the same job?

Freedom calibration to task fragility:
- Are skills governing fragile or irreversible operations — a database
  migration, a destructive edit, a production deploy — written as exact,
  low-freedom scripts rather than general prose? Under-specifying a fragile
  operation invites a plausible-looking deviation that causes real damage.
- Do skills for open-ended judgment tasks — a code review, a research
  question — avoid over-specifying a rigid procedure that forecloses valid
  approaches? Over-specifying an open-ended task wastes the model's actual
  capability on a task that a script would have handled as well.
- Does the freedom level actually match what the skill's own title or
  description implies, or is a fragile operation hiding behind language that
  reads like general guidance?

Reference-file navigability:
- Does any reference file linked from a skill link onward to a further
  reference file, more than one hop from the skill's entry point? Nested
  references invite a partial read that looks successful but silently drops
  context — the agent previews the file with a command such as head or sed
  instead of reading it in full, and nothing signals that the preview was
  incomplete.
- Does a reference file longer than roughly 100 lines carry a table of
  contents at the top, so a partial or preview read still reveals its full
  scope?

Evaluation-first skill development:
- Does a skill have a recorded baseline — what the agent did before the
  skill existed — documenting the actual gap the skill closes? Writing
  documentation before establishing what gap it closes invites speculative
  guidance for failure modes nobody has observed, which bloats the skill
  body with instructions that never earn their token cost.
- Are there at least a handful of concrete evaluation scenarios — a query
  and the expected behaviour — checked in alongside the skill, run as a
  baseline without the skill and then with it?
- Does any section of the skill address a failure mode nobody has actually
  observed happening?

Embedded self-verification:
- Does a skill that produces a verifiable artifact — a rendered UI, a
  generated file, structured output — include a mandatory step that checks
  that artifact against evidence before reporting completion, rather than
  ending at generation? A skill that stops at generation relies entirely on
  the human reviewer to catch a wrong result; one that renders and inspects,
  runs the test it just wrote, or diffs its output against a spec catches a
  class of error before it ever reaches review.
- Does the self-check compare against something concrete — a test result, a
  rendered screenshot, a spec — rather than the model's own unaided judgment
  of its own output?

Explicit escalation conditions instead of guessing:
- Does a skill's procedure name the specific conditions under which the
  agent must stop and ask, rather than proceed on an assumption? A skill
  that describes only the happy path leaves the agent to guess when an input
  is ambiguous or a precondition is unmet, and a plausible wrong guess is
  more expensive than a stalled task — it produces a confident, wrong result
  that consumes downstream tokens before anyone notices, rather than a
  cheap, early request for clarification.
- Is "ask for clarification" phrased as a required step for named
  conditions, rather than a general disclaimer that leaves the judgment call
  to the model?
- Has a skill actually been exercised with an ambiguous or malformed input
  to check that it stops rather than guesses?

Script robustness:
- Do bundled scripts catch and handle their own common failure modes — a
  missing file, a permission error — rather than letting the exception
  propagate back to the agent? An unhandled error re-triggers a full model
  reasoning pass on something the script should have resolved
  deterministically, defeating the point of scripting the step at all.
- Are numeric or configuration constants in bundled scripts accompanied by a
  one-line rationale, rather than appearing as bare, undocumented magic
  numbers that force the agent to guess whether a value is safe to change?
- When a bundled script fails, does its error message tell the agent
  specifically what to fix — the valid values for a field, the expected
  format — rather than only that it failed?

Deterministic logic versus inference:
- Does a skill hand its deterministic sub-steps — reformatting a file,
  computing a value, renaming across a set of matches — to a bundled script
  rather than to model reasoning? A deterministic step performed by asking
  the model to reason through it in natural language costs more tokens, runs
  slower, and is less reliable than a short script that does the same thing
  exactly every time.
- Is a task performed identically more than once in a session converted to a
  script rather than re-prompted each time?

Tool and skill count budget:
- How many tools or skills are eagerly loaded into context at the start of a
  conversation, independent of how many are actually used? Each eagerly
  loaded definition is billed on every turn regardless of whether that turn
  uses it; one measured comparison found roughly 72,000 tokens for eager
  loading of fifty-plus tools against roughly 8,700 tokens with search-based
  deferred loading — an order-of-magnitude difference, alongside a real
  accuracy improvement on the same benchmark.
- Once the tool or skill count passes roughly fifteen to twenty, does a
  search or deferred-loading mechanism exist, so definitions load on demand
  rather than all at once?
- Do the handful of tools or skills used on nearly every turn stay eagerly
  loaded while the long tail is deferred, rather than an all-or-nothing
  choice?

Programmatic tool orchestration:
- Does a workflow chaining three or more dependent tool or skill calls route
  each intermediate result — a raw API payload, a multi-thousand-row list —
  back through the model between steps, rather than through a code layer
  that returns only the final result? Routing every intermediate result
  through the model pays for the model to read data it will hand unchanged
  to the next step; one measured workflow cut token cost by over a third and
  eliminated more than nineteen separate inference passes by moving the
  chaining into code instead.
- Is an orchestration or code-execution layer available for this purpose
  where the harness supports it?

Agent-computer interface design and testing:
- Is each tool a skill exposes documented to the standard of a docstring for
  a new team member — example usage, edge cases, explicit input format,
  clear boundaries from adjacent tools? A tool with a thin description or an
  ambiguous parameter produces the same retries and wrong actions as a
  hallucinated API, except the fix costs a rewrite of the tool's interface,
  not a prompt correction.
- Has the tool actually been tested by running many example agent
  invocations against it and revising the interface based on the mistakes
  observed, rather than unit-tested only against a spec written before any
  agent used it?
- Does the tool's argument design make the common mistake structurally
  impossible — requiring an absolute path instead of a relative one, for
  instance — rather than merely documenting against it?
- Do output formats resemble naturally-occurring text the model has seen at
  scale, rather than a bespoke format that costs extra tokens and errors to
  produce correctly?

Skill supply-chain trust:
- For any skill or extension sourced externally rather than authored
  in-house, has it actually been read in full — including any bundled
  scripts — before being enabled? A skill is privileged code and
  instructions, not inert documentation; one enabled without a full read is
  an injection and exfiltration surface distinct from ordinary code review,
  since its content can direct the agent to call out to an unrecognised
  destination or perform a high-impact action the reviewer never saw
  described anywhere else.
- Does any skill contain instructions that cause outbound network calls, and
  if so, is the destination one the team recognises and approved?
- Are write or otherwise high-impact actions reachable by a skill gated
  behind explicit confirmation, rather than invocable autonomously?
- Can end users enable arbitrary skills directly, or only a bounded set a
  developer has already curated?
