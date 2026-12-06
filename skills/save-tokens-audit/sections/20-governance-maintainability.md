20. GOVERNANCE & MAINTAINABILITY AUDIT
----------------------------------------
Evaluate whether a new developer (or a new AI session) could become productive
without assistance from the original author.

- Is there a README sufficient for a new developer to install, run, and
  understand the project? A missing or outdated README is a direct token cost:
  the agent must infer the environment from file inspection.
- Are non-obvious architectural decisions documented with their rationale?
  (ADRs, inline comments, CLAUDE.md annotations.) Undocumented decisions cause
  agents to "fix" intentional behaviour.
- Are coding standards documented outside AI configuration files, so they
  survive a tool change?
- Is ownership of critical subsystems clear?
- Are known workarounds and temporary fixes documented? Undocumented
  workarounds cause agents to remove them or work around them incorrectly.
- Does the project maintain pre-computed navigation documents — derived
  reference files such as ROUTES.md, DATABASE_SCHEMA.md, MODULES.md, or
  API_SURFACE.md — that give an AI agent a structured map of the codebase
  without requiring full exploration? On large codebases, an agent that must
  explore the repository to orient itself may consume tens of thousands of
  tokens before writing a single line of code. Pre-computed navigation
  documents collapse this into a single compact read. These files should be
  regenerated automatically as part of the build or a scheduled task, not
  maintained by hand.
- Is there a changelog that tracks what changed between releases, maintained
  as a first-class project artifact? A changelog with an [Unreleased] section
  that accumulates changes continuously — and rolls them up at each release —
  serves three purposes: it eliminates release-note archaeology from git log,
  it gives downstream consumers a structured upgrade path (breaking changes,
  removals, and deprecations are grouped separately from features and fixes),
  and it provides an AI agent with a denser, more structured change narrative
  than raw commit history. Evaluate whether: the changelog exists and is
  current; an [Unreleased] section is maintained between releases; breaking
  changes and removals are explicitly grouped and labelled; and changelog
  updates are part of the pull request workflow rather than a release-time
  afterthought.
- Does the project follow a structured documentation framework? Documentation
  that mixes tutorials, task guides, reference material, and conceptual
  explanations into undifferentiated prose forces readers to scan rather than
  navigate. The Diataxis framework distinguishes four types by purpose:
  tutorials (learning-oriented, guides a newcomer through an experience),
  how-to guides (task-oriented, solves a specific problem), reference
  (information-oriented, describes the system accurately), and explanation
  (understanding-oriented, discusses the why). When content type boundaries
  are maintained, an AI agent retrieving documentation finds relevant material
  faster and reads less irrelevant context en route to an answer. Evaluate
  whether the project's documentation can be categorised into these four types
  and whether each category has a predictable home.
- Does an audit or review of this kind have a defined home for its output once
  produced, distinct from the review itself? A recommendation list with
  nowhere to land means the next audit re-derives the same findings, and the
  team re-argues points it already decided against — and rejecting advice
  correctly the first time is itself work, which is lost if the decision is
  not recorded. Evaluate whether: accepted recommendations become tracked work
  items with a link back to the finding that produced them; rejected
  recommendations are recorded together with the reason, not silently dropped;
  the record lives in the repository where an AI agent can read it, rather
  than only in an external issue tracker; and a subsequent audit is expected
  to read this record before restating a prior finding as if it were new.
