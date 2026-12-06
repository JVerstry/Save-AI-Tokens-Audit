Contents of this section:
- Level 1 — Static analysis (runs on every commit, must be fast)
- Level 2 — Asset processing (runs before compilation)
- Level 3 — Compilation
- Out-of-pipeline
- Pre-commit gate
- Commit message convention
- API contract validation
- Schema-derived types and clients
- Diff review gate for AI-generated changes
- Delivery performance metrics
- Flakiness
- Feedback-loop latency against agent tool timeouts
- CI failure legibility to the agent (only if the project has CI)

15. BUILD PIPELINE AUDIT
-------------------------
Evaluate the automated delivery pipeline. Each level should gate the next:
a failure at any level stops the pipeline.

Level 1 — Static analysis (runs on every commit, must be fast):
- Code style enforcement (linters, formatters).
- Dead code detection.
- Forbidden design patterns.
- Project-specific convention checks (e.g. no color values outside the defined
  palette, no prohibited symbols). These checks belong at Level 1, not
  duplicated in the test suite.
- Secret scanning (no credentials in committed files).

Level 2 — Asset processing (runs before compilation):
- Image optimisation and format conversion.
- Font subsetting.
- Any other static resource transformation.
Note: this step should be automated, not manually triggered. Manual asset
processing introduces human error and inconsistency.

Level 3 — Compilation:
- Framework build (Astro, Vite, webpack, or equivalent).
- Code minification and tree-shaking.
- SEO artifact generation (sitemaps, robots.txt, structured data files).

Level 4 — Test suite (see Testing Audit for detail).

Level 5 — Deployment.

Out-of-pipeline: smoke tests against the live production URL, independent of
the local build, run after every deployment.

Pre-commit gate: check whether commits are blocked at the source by a
pre-commit hook enforcing Level 1 checks. A hook that runs before the commit
is entered into history is stronger than CI alone, which catches failures
after they are already shared — and after an agent may already have been asked
to investigate the failure.

Commit message convention:
- Are commit messages validated by automated tooling (commitlint or equivalent)
  against a structured type/scope/description format (e.g. Conventional
  Commits)? A structured commit history serves two purposes directly relevant
  to AI-assisted development: it enables automated changelog generation
  (eliminating manual release note work) and it gives an AI agent a
  machine-parseable change narrative that is far cheaper to process than
  unstructured prose. Check whether the convention is: documented, enforced
  at commit time rather than in review, and applied consistently to
  squash-merges so contributor noise does not pollute the mainline history.

API contract validation:
- For projects that expose HTTP APIs, is an OpenAPI/Swagger specification
  maintained or generated? Is the spec validated in CI to match runtime
  behaviour? Machine-parseable API contracts reduce the context an AI agent
  needs to understand an API surface — instead of reading scattered handler
  files, the agent reads one structured document. They also enable automated
  client generation, mock servers, and documentation — all eliminating
  manual work that would otherwise be billed in tokens or engineering hours.
  Evaluate whether the spec is: generated from code (preferred, stays in sync
  automatically) or hand-maintained (acceptable if a CI validation step catches
  drift), current (not describing a previous API version), and accessible to
  consumers.

Schema-derived types and clients:
- For projects with a database schema, or another formal schema that code is
  generated from or must match (an ORM model, a protobuf or GraphQL
  definition), are the data-access types, query types, or clients derived
  from the schema or migrations by a generator, rather than maintained by
  hand? Hand-written types drift from the real schema, and the agent then
  reads stale types and guesses column or field names; the mistake surfaces
  at runtime or in review and costs a correction session.
- Does one documented command regenerate them, wired into installation or
  build so a fresh checkout is never stale? If the generated output is
  committed, does CI regenerate it and fail on any difference from the
  committed files, new untracked files included — through the generator's own
  check mode where it has one, or by regenerating and comparing? If it is not
  committed, is it guaranteed to exist before type-checking and tests run?
- Does the AI configuration say that generated files are never edited by hand,
  and name the regenerate command? Are generated files marked as such, so the
  agent does not spend context reading them or edit output that the next
  regeneration overwrites?
- Does a schema or migration change arrive in the same change as its
  regenerated types, and does the diff review gate flag one without the other?
  If the project uses migrations and the tool offers it, does CI check that the
  schema definition and the migration history agree, and that migrations from
  parallel branches do not conflict?

Diff review gate for AI-generated changes:
- Is every diff produced by an AI agent reviewed before it is staged or
  committed — specifically checked for: modifications to files outside the
  stated task scope, unexpected dependency additions or removals, schema or
  migration changes, and modifications to security-sensitive paths? The
  pre-commit hook enforces static analysis; this is a semantic review step
  that catches AI-specific failure modes a linter cannot detect. An agent that
  modifies ten files when asked to change one is a signal that scope control
  failed, not a normal outcome to accept silently.

Delivery performance metrics:
- Are the four DORA key metrics measured and trended: deployment frequency,
  lead time for changes (commit to production), change failure rate, and mean
  time to recover? These metrics translate pipeline investment into business
  language: deployment frequency measures delivery speed; lead time is the
  queue length; change failure rate is the cost of insufficient testing; MTTR
  is the cost of insufficient observability and runbook quality. A project that
  does not measure these cannot know whether its pipeline improvements are
  working. For AI-assisted projects specifically, DORA metrics surface whether
  the workflow is accelerating delivery or merely shifting the bottleneck —
  useful information that code review and test coverage cannot provide.

Flakiness: are flaky tests (tests that pass locally but fail intermittently
in the pipeline due to timing or environment differences) isolated from
deterministic tests? An agent asked to investigate a flaky test failure burns
tokens on a non-deterministic problem. Flaky tests should be quarantined and
tracked separately from the main suite.

Feedback-loop latency against agent tool timeouts:
- Does the project know which of its commands — a full build, the complete
  test suite, a pre-commit hook — exceed the AI agent's tool call timeout
  (commonly around two minutes)? A command that runs longer than this does
  not fail; the tool call watching it does, and the agent typically
  misdiagnoses this as a command failure before working out that the command
  simply had not finished. This produces a wrong diagnosis and a wasted
  correction cycle every time it recurs, until someone documents the actual
  behaviour.
- Is there a documented pattern for running a slow command in the background
  and polling its output or log file, rather than waiting on it
  synchronously? Without this, an agent either times out repeatedly on the
  same slow command or learns to avoid running it at all.
- Are pre-commit hooks in particular scoped to fast checks only (Level 1
  static analysis), with expensive verification — a full build, the complete
  test suite — deferred to CI or an explicit pre-push step? A pre-commit hook
  that runs a full build is the single most common instance of this problem:
  it turns every commit into an operation that risks timing out the agent
  trying to make it.

CI failure legibility to the agent (only if the project has CI):
- Can the agent, with the credentials it actually has, list recent runs for a
  branch, see which job and step failed, and read only the failed step's log —
  through the CI provider's command-line tool or API — without a human pasting
  it? A failure the agent can only see in a browser
  costs a person round trip on every red build; one it can only read as a
  whole multi-megabyte log costs context on passing lines. Are the retrieval
  path and the access scope it needs documented in the AI configuration?
- Does CI report failures in a compact, structured form — error annotations
  tied to a file and line, a short failure summary, noisy sections grouped —
  so the useful part is small and comes first? Do build and test steps print
  only failures at normal verbosity?
- Is there a defined way to wait for a run to finish, such as a watch command
  that exits non-zero on failure, rather than the agent polling by repeated
  calls? Is a failure on a pull request distinguishable from a flaky or
  infrastructure failure at a glance, so the agent does not investigate a
  problem the code did not cause?
