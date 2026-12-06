# Priority list

Items ready to be carried out, in priority order. Source backlog: [todo.md](todo.md). Effort is a rough guess in hours. Used by `/nextplease`.

Every `study` item produces a candidate entry in `work-in-progress/TopicCandidates.md` (status Undecided) and never edits the audit prompt itself: only Selected candidates are integrated, and only when the maintainer starts that step (see `CLAUDE.md`).

| # | Item | Kind | Effort | Critical path | Decisions | Notes |
|---|------|------|--------|---------------|-----------|-------|
| 1 | **T7** Prompt caching auditing | study | 2–3 | no | ready | Added 2026-10-08. v3.0 mentions prompt cache once, in passing; nothing audits prefix stability, cache-busting changes, TTL choice, fan-out prefix sharing or hit-rate measurement. Primary source for Anthropic: https://platform.claude.com/docs/en/build-with-claude/prompt-caching (OpenAI and Gemini docs still to locate). Detail in todo.md. Placement (Cost, AI Configuration or a new subsection) decided at triage. |
| 2 | **T1** Characterization tests before refactoring | study | 1–2 | no | ready | Strongest gap. v3.0 covers regression tests after a bug fix and caller impact analysis, but nothing pins existing behavior before a refactor. Fits the Testing Audit. Confirm against primary sources before drafting. |
| 3 | **T2** CI failure legibility to the agent | study | 1–2 | no | ready | Can the agent retrieve and read CI failures cheaply (e.g. `gh run view`) or does a human paste logs? Pairs with the feedback-loop latency check. Fits the Build Pipeline Audit. |
| 4 | **T3** Pull request description discipline | study | 1 | no | ready | Summary, testing steps, linked issue. v3.0 only mentions changelog updates in the PR workflow. Fits Governance or Build Pipeline. |
| 5 | **T4** Schema-to-type generation drift | study | 1–2 | no | ready | Types generated from SQL migrations or a Prisma-style schema, regenerated automatically and checked in CI. v3.0 covers OpenAPI-from-code only. Extends API contract validation and data migration. |
| 6 | **T5** Make this contribution a skill | build | 0.5 left | no | needs your go-ahead | Built, installed and tested 2026-12-06; shipped as v3.1 in the working tree (see todo.md and `archive/Delta v3.1 from v3.0.md`). Remaining: commit (your go-ahead), optional re-run on TradingViewMCP, two prompt findings to log as Undecided candidates. |
| 7 | **T6** N+1 queries and memory leaks | study | 1 | no | ready | Low priority. The Performance Audit only names generic quadratic cost curves. Not token-focused: the study should recommend whether it belongs in this audit at all. |

Sourcing caveat for T1–T4 and T6: they come from an unsourced overview of "popular Claude Code skills" (pasted 2026-10-03) that conflates skills with slash commands and sub-agents. Treat them as leads and confirm against primary Claude Code docs before drafting any candidate text.
