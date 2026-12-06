Contents of this section:
- Unit tests
- Integration tests
- Build verification tests
- End-to-end tests
- Snapshot and approval tests
- Characterization tests before refactoring
- Regression tests
- Query-count detection
- Pipeline repair behaviour
- AI-generated tests
- Coverage
- Test parallelization and wall-clock budget

16. TESTING AUDIT
------------------
Evaluate whether the test suite is complete, correctly levelled, and
maintainable.

Unit tests:
- Pure, deterministic logic with no browser, network, or filesystem access.
- Every exported function with conditional logic has at least one test.
- Test names describe behaviour, not structure ("formats city with region"
  not "test 3").
- Assertions are explicit, not merely truthy ("toMatch(/^\-?\d+\.\d+$/)"
  not "not.toBe('')").
- Tests must be run in isolation first to confirm they pass on their own,
  then the full suite must be run to confirm no regressions. Both steps are
  required; neither alone is sufficient.

Integration tests:
- Verify data flow between combined modules, build plugins, database
  connections, and API endpoints.
- Do not re-test pure logic already covered at the unit level.

Build verification tests:
- Programmatic validation of build output: directory structure, expected files,
  SEO metadata correctness, Schema.org validity, HTML integrity, encoding.
- When a new page, meta tag type, or schema type is added, a corresponding
  assertion must be added at this level.

End-to-end tests:
- Simulate real user behavior in a headless browser (Playwright or equivalent).
- Every form action (create, edit, delete) has a happy-path test.
- Every field resolved by automated UI logic (autocomplete, dynamic population)
  is asserted by name with a format check, not merely "non-empty".
- Assertions wait explicitly on state transitions (waitForSelector,
  waitForResponse, or equivalent). Never assume UI updates are synchronous.
- Do not call application logic directly via page.evaluate to test business
  rules; that belongs at the unit level. page.evaluate is acceptable only to
  verify wiring (e.g. confirming a function is exposed on a global object).

Snapshot and approval tests:
- For outputs with complex or human-readable structure — HTML rendering, JSON
  transformations, report generation, email bodies, CLI output — are
  approval-based snapshot tests used? This approach commits a ".approved"
  baseline alongside the test; a failing test shows a human-readable diff
  between the approved and actual output, rather than an inscrutable assertion
  failure. Snapshot tests reduce brittle assertion maintenance significantly
  for complex structures and make regressions immediately legible. Evaluate
  whether a snapshot review workflow exists (who reviews diffs, when approved
  files are updated, and how AI-generated snapshot approvals are handled).

Characterization tests before refactoring:
- Is there a rule that, before an AI-assisted refactor of code with weak or
  missing tests, the agent first runs or writes tests that record the current
  outputs of the code it will touch — edge cases and apparent bugs included —
  commits them before changing production code, and reruns them unchanged
  after the refactor, so a change in behaviour is detected rather than assumed
  absent? Passing the existing suite alone is not evidence that behaviour was
  preserved: a refactor can change behaviour the suite never checked.
- Are these pinning tests kept apart from specification tests, since they
  record what the code does rather than what it should do? Are
  non-deterministic values such as timestamps and identifiers frozen or
  masked? Does a failing pin mean stopping to ask, not updating the baseline,
  consistent with the "tests are the spec" principle under Pipeline repair
  behaviour?
- Is the refactor taken in small increments, with the pins rerun after each,
  and does the project list modules that are both untested and frequently
  changed, so an agent knows to pin behaviour before touching them?

Regression tests:
- Every confirmed bug fix is accompanied by a coded test that reproduces the
  original failure. This test must fail before the fix and pass after.
- The production smoke suite (if present) should be kept separate from the
  local pipeline and run only against the live deployment URL. Tests in this
  suite are expected to fail before deployment; leaving them failing visibly
  preserves the gap as an explicit signal.

Query-count detection:
- If the project uses an ORM or another layer that loads related data lazily,
  can it detect N+1 queries — one query per row of a loaded list — before
  production: query-count assertions in tests, a mode that raises or logs on
  lazy loading, or a development-time detector? The pattern is invisible on a
  small development dataset and passes functional tests, so it reaches
  production and is paid for in latency, database cost, and a rework session
  to find it. Does the normal test command run the check, so the agent meets
  it without being asked?

Pipeline repair behaviour:
- When a test fails during pipeline execution, the correct response is to fix
  the code, not the test. Tests are the spec. Check whether this principle is
  stated and whether there is a confirmation requirement before any test
  modification is permitted. An agent that modifies tests to make them pass
  silently encodes wrong behaviour and removes the safety net for future changes.

AI-generated tests:
- Are tests generated by an AI agent reviewed by a human before being merged?
  An unreviewed AI-generated test may assert the wrong thing, passing while
  encoding an incorrect assumption. This produces a false sense of coverage
  that is more dangerous than no test at all.

Coverage:
- Is coverage measured? Is there a minimum threshold? Is the threshold
  enforced in the pipeline?

Test parallelization and wall-clock budget:
- Is the test runner configured to execute tests in parallel? Most modern
  runners parallelize by default, but many projects never verify this, or
  have disabled it at some point to work around a flaky shared fixture. A
  suite that runs serially when it could run in parallel is a suite an agent
  eventually stops running in full — either skipping verification and
  reporting success it never observed, or re-paying the same wait on every
  edit within a session.
- Can the suite actually be parallelized, or does something force
  serialization regardless of runner configuration? Shared fixtures, a single
  test database, fixed network ports, a shared temp directory, and
  order-dependent state (a test that only passes because an earlier test left
  data behind) all block parallel execution. This is a design property of the
  tests, not a flag to flip.
- Is wall-clock time per test level (unit, integration, end-to-end) known and
  recorded anywhere? A project that cannot state how long its suite takes has
  no basis for deciding whether parallelization, splitting, or a faster
  subset is worth the effort.
- Does a fast subset exist — unit tests only, or a tagged smoke subset — that
  an agent can run after every edit, distinct from the full suite reserved
  for pre-commit or CI? Running the full suite after every small change, when
  a subset would catch the same class of regression in a fraction of the
  time, is a recurring and avoidable cost.

Note: see also the Flakiness check in the Build Pipeline Audit. Enabling
parallel execution is often what exposes order-dependent tests that were
previously passing only by accident of serial execution order.
