Contents of this section:
- Priority and conflict resolution
- Scope control
- Ask-vs-proceed thresholds
- Negative rules paired with directions
- Dependency policy
- Bug investigation protocol
- Testing policy
- Source of truth hierarchy
- API and library verification
- Anti-hallucination rule coverage
- Architecture preservation
- Profiling-before-optimising
- Documentation synchronisation
- Impact analysis
- Persistent architectural knowledge
- Context token efficiency
- Hierarchical context loading
- Per-session baseline budget
- Permission and approval friction
- Machine portability
- Pre-commit gate
- Behavioral health check
- AI configuration conflicts
- Referential rot
- Context staleness on dependency upgrades
- Conversation lifecycle management
- Prompt cache design

1. AI CONFIGURATION AUDIT
--------------------------
Locate and read any AI configuration files (CLAUDE.md, AGENTS.md, Cursor rules,
Copilot instructions, or equivalent). Evaluate each of the following. Mark each
as PRESENT, PARTIAL, or MISSING — do not summarise without a verdict. Use N/A
for a check that cannot apply to this project (a dependency policy in a
project with no dependencies) and UNKNOWN for a check that needs evidence you
cannot see (version-control history, how a tool compacts its context). A check
you could examine and found nothing for is MISSING. Report the verdicts as a
compact block after RECOMMENDATION DEPENDENCIES, so the ranked
recommendations remain the main deliverable.

This section has the highest token impact of any audit section. A weak AI
configuration file forces the agent to re-derive context every session, make
implicit tradeoff decisions, produce wider diffs, and generate rework.

Priority and conflict resolution:
- Does a priority hierarchy exist defining what wins when guidelines conflict?
  Example of a strong hierarchy: Correctness > Tests passing > Minimal scope >
  Style consistency. A file without this forces the agent to make implicit
  tradeoff decisions, producing inconsistent results across sessions.

Scope control:
- Is the AI explicitly prevented from touching code outside the current
  request's execution path? The rule must cover modification, refactoring,
  moving, reformatting, commenting out, renaming, and deletion — not just
  deletion alone. Scope creep is a direct token multiplier.
- Is there a pattern-discovery rule requiring the agent to search the codebase
  for existing implementations before writing new code? (Search before create;
  reuse before invent; extend before duplicate.) Without this, the agent
  generates duplicate implementations that cost tokens to reconcile later.

Ask-vs-proceed thresholds:
- Are the conditions for acting autonomously vs. stopping to ask explicitly
  defined? "Ask if uncertain" is not sufficient — uncertainty is constant.
  Strong examples: proceed when only one interpretation exists and the change
  is reversible; stop when multiple valid interpretations exist and the choice
  affects architecture, or when data loss is possible. Poorly defined thresholds
  cause either excessive interruptions or unchecked autonomous decisions, both
  of which waste tokens.

Negative rules paired with directions:
- Are prohibitions paired with explicit alternatives? "Don't do X" without
  "instead do Y" causes agent execution stalls and follow-up sessions to
  unblock. Check every negative rule for a paired positive direction.

Dependency policy:
- Are criteria defined for adding, justifying, and removing packages? A strong
  policy includes: check existing dependencies first; prefer native platform
  APIs; avoid packages for functionality achievable in a small number of lines;
  treat any new client-side runtime dependency as an architectural decision
  requiring explicit confirmation. Undisciplined dependency growth expands the
  context the agent must understand.

Bug investigation protocol:
- Is there a structured debugging sequence? A strong protocol follows:
  Reproduce → Locate → Hypothesise → Verify → Apply minimal fix → Retest.
  The protocol should also state that tests are the spec — fix the code to
  satisfy the test, not the test to satisfy the code — and that test
  modifications require explicit confirmation before proceeding. Without this,
  agents guess at causes and produce multiple incorrect fix attempts.

Testing policy:
- Is there a rule requiring tests to be written alongside new logic?
- Is there a rule that new extractable functions must be extracted into testable
  modules before being tested (not tested via page.evaluate or equivalent)?
- Is there a rule that the full test suite must be green before a feature is
  declared complete, with no exceptions for speed? Skipping the gate trades a
  small token saving now for a much larger rework cost later.

Source of truth hierarchy:
- When the agent needs to understand repository behaviour, is there a defined
  consultation order? A strong hierarchy: current file contents → existing
  tests → existing implementation patterns → documentation. The rule must
  explicitly prohibit inventing behaviour without checking. Hallucinated
  repository facts are a significant source of incorrect implementations and
  wasted correction tokens.

API and library verification:
- Does the configuration instruct the agent to verify local type definitions,
  existing usage patterns, and current framework version before using unfamiliar
  APIs or package arguments? Hallucinated API parameters and deprecated method
  signatures are a common token sink: the agent produces code, the error
  surfaces, and a correction session follows. The rule should require checking
  actual local types and existing call sites before assuming an API shape.

Anti-hallucination rule coverage:
- For each major framework or library in the stack, do the configuration rules
  explicitly name deprecated APIs, removed methods, renamed imports, or phantom
  features that the AI is known to hallucinate for that specific version?
  General API verification rules instruct the agent to check types before using
  an API; this check asks whether the most common hallucination surfaces for
  this project's specific stack are proactively named and forbidden. A project
  on Next.js 15 should have rules naming the APIs that were removed or renamed
  from Next.js 14. Without this, the agent re-learns the same hallucination
  failures across every session.

Architecture preservation:
- Is the agent explicitly prohibited from introducing new architectural layers
  (service layers, factories, dependency injection containers, repository
  patterns, adapters) unless explicitly requested? Extending existing patterns
  before creating new ones must be a stated rule, not an implied preference.
  Unsolicited architectural additions expand the context of every future session.

Profiling-before-optimising:
- Is there a rule that performance optimisation requires measurement first?
  Agents optimise based on assumptions by default. The rule should state:
  do not optimise without profiling; identify the actual bottleneck; change
  only what measurement identifies. Assumption-based optimisation produces
  complexity that costs tokens to maintain and often requires reverting.

Documentation synchronisation:
- Is there a rule requiring the agent to update affected documentation,
  CLAUDE.md sections, command references, and architectural notes when code
  changes make them stale? Stale documentation forces re-derivation in future
  sessions, burning tokens reconstructing context that should already be written.

Impact analysis:
- Before modifying a public interface (exported function, API route, shared
  component, data shape), is the agent required to identify all callers,
  consumers, tests, and documentation that reference it? This check is only
  meaningful if it also requires updating all affected locations in the same
  change — not just identifying them. Missed callsites produce broken builds
  that trigger additional correction sessions.

Persistent architectural knowledge:
- Does the project maintain a persistent call-graph or dependency map that
  survives context resets between sessions (Graphify, CRG, ADRs, or
  equivalent)? If a tool is present, evaluate whether there is also an explicit
  behavioral instruction to use it for impact analysis — the tool without the
  instruction is incomplete. Losing architectural context on every session reset
  is one of the largest sources of repeated token expenditure in AI-assisted
  projects.

Context token efficiency:
- Is the root configuration file lean, or does it contain hyper-specific module
  rules that bloat every session's context? Specific module rules should live
  in scoped subdirectory files (e.g. .claude/rules/ with glob frontmatter) that
  are loaded only when relevant files are open. A bloated root configuration
  file has a direct, measurable token cost on every session.
- Is the configuration file free of content that duplicates information already
  machine-readable elsewhere — package.json engine constraints, tsconfig.json
  targets, linter rules? CLAUDE.md should contain decisions not derivable from
  other files. Duplication inflates per-session token cost without adding
  information.
- Is the root AI configuration file under a defined size ceiling (e.g. 2,000–
  3,000 tokens)? A file that has grown beyond this range becomes a hidden cost
  multiplier on every session. Flag files that have never been pruned; the
  oldest rules are the most likely to be stale or redundant.

Hierarchical context loading:
- Is the always-loaded base context kept under a defined token ceiling (e.g.
  8,000 tokens), with module-specific and task-specific rules loaded only when
  relevant files are open — via glob-scoped configuration files or on-demand
  subagent context? Projects that load all rules upfront pay a per-message token
  cost on rules that are irrelevant to the current task. The base configuration
  should contain only universal rules; detailed module conventions belong in
  scoped files that are loaded only when those modules are in scope.

Per-session baseline budget:
- Has the total context loaded at the start of an ordinary session — root
  configuration, skill frontmatter descriptions, tool and MCP server schemas,
  and any auto-loaded memory or index file — ever been measured as a single
  number? Section 2 (Agent Skills Audit) establishes that task-specific
  content should load on demand rather than unconditionally; this check asks
  for the measurement that makes that principle verifiable. Without a number,
  whether the baseline is lean is a matter of opinion, and the baseline tends
  to grow unnoticed as configuration, skills, and connected tools accumulate
  over the project's life.
- Is a ceiling stated for that baseline, and is growth against it noticed —
  reviewed when a new skill, rule, or server is added, not discovered later
  because an agent is running slower or costing more than expected?
- Is the set of connected tools and MCP servers reviewed against what the
  project actually uses? Every connected server contributes its tool schemas
  to the context of every session regardless of whether the current task needs
  it — the same unconditional-loading cost section 2 identifies for skills,
  applied to tooling instead of instructions.
- Where the harness supports it, are tool or server schemas loaded on demand
  rather than upfront? A server connected for a single prior task and never
  disconnected is a standing cost paid by every session since.

Permission and approval friction:
- Are common, genuinely read-only operations (reading a file, listing a
  directory, running a read-only status command) pre-approved in project
  settings, so routine work does not stop for a human approval prompt on every
  occurrence? Each individual prompt is a small cost, but the frequency is
  high, and each one stalls the agent and often produces a retry or a detour
  through a different tool while waiting.
- Is that pre-approval configuration committed in the repository rather than
  set only in one developer's local, personal configuration, so every session
  and every contributor inherits the same reduced friction?
- Do genuinely irreversible or destructive operations remain gated behind
  explicit approval? An allowlist broad enough to swallow everything trades a
  small, frequent cost for a large, occasional one — a worse trade, not a
  better one.

Machine portability:
- Are absolute filesystem paths hardcoded into configuration files? These break
  silently on any machine other than the original. Recommend abstracting into
  environment variables or a non-committed local override file (e.g.
  CLAUDE.local.md). If hardcoded paths are intentional and documented as a
  known constraint, note that explicitly rather than flagging as a defect.

Pre-commit gate:
- Is there a pre-commit hook that prevents committing code that fails static
  analysis or unit tests? This is a stronger pipeline gate than CI alone,
  because it catches failures before they enter the shared history and before
  an agent is asked to investigate a CI failure in a correction session.

Behavioral health check:
- Does the configuration file include observable signals that confirm the
  guidelines are being followed in practice? Examples: narrow diffs with no
  adjacent changes, test files appearing alongside new logic, clarifying
  questions arriving before implementation rather than after mistakes. Without
  this, a configuration file is aspirational documentation with no feedback
  loop — there is no signal when it stops working and token waste resumes.

AI configuration conflicts:
- Are there multiple AI configuration files (CLAUDE.md plus .cursor/rules plus
  Copilot instructions, etc.) that could produce conflicting guidance? Conflicting
  configurations cause the agent to receive contradictory instructions, producing
  unpredictable behaviour and requiring manual correction sessions to resolve.

Referential rot:
- Do AI configuration files reference functions, files, classes, or architectural
  patterns that no longer exist in the codebase? This failure — referential rot —
  occurs silently when code is refactored without updating the configuration.
  It is distinct from the documentation synchronisation rule above, which fires
  when you make changes; referential rot is drift that has already accumulated
  undetected. Check: do any named symbols, file paths, or command references in
  configuration files fail to resolve in the current source tree?

Context staleness on dependency upgrades:
- Is there a process that flags the AI configuration file for review when major
  dependency versions change? A CLAUDE.md that accurately described a project on
  framework version N becomes actively misleading after a migration to version
  N+1, even if no configuration rule was explicitly wrong — the conventions,
  API names, and patterns it describes may have changed. Configuration review
  should be a required step in upgrade checklists, triggered by dependency
  version bumps in the package manifest, not only by code changes the team
  makes directly.

Conversation lifecycle management:
- Is there a rule instructing the agent to start a fresh session when context
  approaches capacity (e.g. 50–60% of the context window)? Long sessions
  accumulate noise from intermediate tool results, failed attempts, and
  superseded reasoning. This degrades model output quality even before the hard
  context limit is reached, and reduces prompt cache efficiency as the session
  grows. A rule defining when to end a session — not just what to put in it —
  is a direct token and quality safeguard.

Prompt cache design:
- Do the parts of the project that build prompts or requests — application
  code, or an agent harness the project controls — place stable content
  (instructions, tool definitions, reference documents) before volatile
  content (a timestamp, a request or user identifier, a working-tree status,
  retrieved snippets)? The major vendors' prompt caches match an exact
  prefix, so one changed token early in a request makes everything after it
  miss the cache and be reprocessed at full input price. Where the project
  controls none of this, mark the check N/A for its own files and UNKNOWN for
  what the tool does on its behalf.
- Is the tool list built deterministically — stable names, descriptions,
  schemas, and order — and held constant for the life of a session or job? Are
  the model, the effort or reasoning setting, and the output format likewise
  fixed, rather than switched mid-task? A change to any of these typically
  invalidates the cached prefix, and the agent pays again to re-read what it
  had already read.
- Is the conversation append-only, or are earlier turns summarised, truncated,
  or rewritten on every request? Rewriting history moves the prefix and
  defeats the cache.
- Is the stable prefix long enough to be cacheable at all? Vendors set a
  minimum length below which a request is processed uncached without any
  error, and some require explicit cache markers on the last block that is
  identical across requests while others cache automatically. Does the
  project know which applies to the models it uses?
- Does the AI configuration say which mid-session actions — changing the
  model or effort, adding or removing tool servers — cost a full re-read of
  the context, so they are taken deliberately and at a session boundary?
