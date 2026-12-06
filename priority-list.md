# Priority list

Items ready to be carried out, in priority order. Source backlog: [todo.md](todo.md). Effort is a rough guess in hours. Used by `/nextplease`.

Every `study` item produces a candidate entry in `work-in-progress/TopicCandidates.md` (status Undecided) and never edits the audit prompt itself: only Selected candidates are integrated, and only when the maintainer starts that step (see `CLAUDE.md`).

| # | Item | Kind | Effort | Critical path | Decisions | Notes |
|---|------|------|--------|---------------|-----------|-------|
| 1 | **Decide C57, C59, C60, C61** | decision | 0.5 (yours) | no | needs your decision | Four candidates left To investigate (weak or partly unverified evidence): C57 characterization tests, C59 PR descriptions, C60 schema-derived types, C61 N+1 and leak detection (shrink to N+1 only, or reject). Each entry says what must be settled. |

The studies T7, T1-T4 and T6 and the T5 skill work are finished (2026-12-06); their findings are the candidates above. T1-T4 and T6 started from an unsourced overview of "popular Claude Code skills", so the studies re-checked them against primary docs: the evidence for C57 and C59 is weak or correlational, as their Notes say.
