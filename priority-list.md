# Priority list

Items ready to be carried out, in priority order. Source backlog: [todo.md](todo.md). Effort is a rough guess in hours. Used by `/nextplease`.

Every `study` item produces a candidate entry in `work-in-progress/TopicCandidates.md` (status Undecided) and never edits the audit prompt itself: only Selected candidates are integrated, and only when the maintainer starts that step (see `CLAUDE.md`).

| # | Item | Kind | Effort | Critical path | Decisions | Notes |
|---|------|------|--------|---------------|-----------|-------|
| 1 | **Push and tag 3.2** | release | 0.1 | no | needs your decision | v3.1 is pushed and tagged (`v3.1`, 2026-12-06). v3.2 is complete (eight blocks, C52-C58 except C59, C60, C61; see `archive/Delta v3.2 from v3.1.md`) and committed locally only. The GitHub remote now redirects to `JVerstry/Save-AI-Tokens-Audit`: update `origin` if you want to stop the redirect notice. |
| 2 | **Pre-commit hook running `scripts/build-skill.sh --check`** | build | 0.5 | no | ready | Flagged as a finding by three audit runs on this repository and by the T5 notes: the rule "regenerate the skill with every prompt change" is only a sentence in `CLAUDE.md`. A versioned hooks directory plus `core.hooksPath`, running the 5-second check. Optionally also an installed-copy drift check. |

Done 2026-12-06: the T5 skill work (released as v3.1) and the queue studies T7, T1-T4 and T6, whose findings became candidates C54-C61. All candidates are now Processed or Rejected (C59 Rejected; C57, C60, C61 studied and written into v3.2). T1-T4 and T6 started from an unsourced overview of "popular Claude Code skills", so the studies re-checked them against primary docs.
