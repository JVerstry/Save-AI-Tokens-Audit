# Priority list

Items ready to be carried out, in priority order. Source backlog: [todo.md](todo.md). Effort is a rough guess in hours. Used by `/nextplease`.

Every `study` item produces a candidate entry in `work-in-progress/TopicCandidates.md` (status Undecided) and never edits the audit prompt itself: only Selected candidates are integrated, and only when the maintainer starts that step (see `CLAUDE.md`).

| # | Item | Kind | Effort | Critical path | Decisions | Notes |
|---|------|------|--------|---------------|-----------|-------|
| 1 | **Push and tag 3.2** | release | 0.1 | no | needs your decision | v3.1 is pushed and tagged (`v3.1`, 2026-12-06). v3.2 is complete (eight blocks, C52-C58 except C59, C60, C61; see `archive/Delta v3.2 from v3.1.md`) and committed locally only. The GitHub remote now redirects to `JVerstry/Save-AI-Tokens-Audit`: update `origin` if you want to stop the redirect notice. |
| 2 | **Draft v3.3 with C62** | release | 1.5 | no | needs your go-ahead | C62 is Selected (decided 2026-12-06, C63 folded in): review each agent definition for fit as a subagent (isolation, tool restriction, own model or parallelism, or duplication of a skill), placed in the Agent Delegation and Orchestration Audit after the least-privilege bullet. Wording is "review for fit", never "convert": no vendor prefers skills over agents. Starting it is your call (integration gate). |
| 3 | **Study page speed and mobile performance** | study | 2 | no | none | From the maintainer, 2026-12-07. v3.2 covers it only in part: Performance Audit (budget, Core Web Vitals "measured and tracked", images, lazy loading) and one Core Web Vitals line in the SEO Audit. Nothing mentions mobile, field versus lab data, or PageSpeed Insights, Search Console and WebPageTest. Produces candidates (Undecided); the prompt is not edited. See the "Page speed and mobile performance auditing" item in `todo.md`. |

Done 2026-12-06: the pre-commit hook (built, tested: stale skill blocked, unstaged skill blocked, clean commits pass), the T8 study and its triage (C62 Selected, C63 merged into it), the T5 skill work (released as v3.1) and the queue studies T7, T1-T4 and T6, whose findings became candidates C54-C61. All candidates are now Processed or Rejected (C59 Rejected; C57, C60, C61 studied and written into v3.2). T1-T4 and T6 started from an unsourced overview of "popular Claude Code skills", so the studies re-checked them against primary docs.
