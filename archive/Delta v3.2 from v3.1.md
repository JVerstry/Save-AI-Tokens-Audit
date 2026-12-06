# Delta: v3.2 ← v3.1

Net: +80 lines (1847 → 1927). No section added, removed or renumbered, so
the section numbers cited in earlier delta docs and in TopicCandidates.md stay
valid. Five blocks, all from candidates triaged Selected on 2026-12-06: two
are fixes to defects found while testing the v3.1 skill, three are new checks
from the queue studies.

## ROLE & CONSTRAINTS and AUDIT SEQUENCE

- **Unattended runs** *(new, C52)*: when no one can answer the clarifying
  question (an unattended, scheduled or delegated run), state the assumption
  at the top of the output and continue instead of stalling.
- **Parallel execution option: size signal** *(changed, C52)*: "large enough"
  now means roughly more than fifty source files, judged from a file listing
  before the audit begins. Before, every run had to invent a threshold.

## Section 1 — AI Configuration Audit

- **Verdict vocabulary and placement** *(changed, C53)*: adds N/A (a check
  that cannot apply to the project) and UNKNOWN (a check that needs evidence
  the auditor cannot see) to PRESENT, PARTIAL and MISSING, and says that a
  check which could be examined and found nothing is MISSING. The verdicts are
  reported as a compact block after RECOMMENDATION DEPENDENCIES. The closing
  token-accounting guardrail (UNKNOWN, not MISSING) was reworded to agree.
- **Prompt cache design** *(new, C54)*: volatile content placed before stable
  content; a non-deterministic or changing tool list; model, effort or output
  format switched mid-task; rewritten conversation history; a prefix below the
  cacheable minimum or without the markers a vendor requires; and whether the
  configuration says which mid-session actions cost a full re-read. Replaces
  the single passing mention in "Conversation lifecycle management", which is
  kept.

## Section 15 — Build Pipeline Audit

- **CI failure legibility to the agent** *(new, C58)*: whether the agent can
  list runs, find the failed step and read only its log without a human
  pasting it; whether CI reports failures compactly (annotations, a short
  summary, grouped noise); and whether there is a defined way to wait for a
  run and to tell a code failure from a flaky or infrastructure one.

## Section 19 — Cost Audit

- **Cache lifetime, spacing and write premium** *(new, C55)*: whether the
  lifetime is chosen per workload, whether scheduled jobs fire just beyond it,
  whether shared prefixes are written once before a batch, and whether the
  cost model includes the write premium and read discount.
- **Cache measurement and fan-out prefix sharing** *(new, C56)*: whether the
  cache read and creation counts are tracked as a hit ratio, and whether
  parallel workers with a shared prefix start one request first and share the
  same model, effort, tools and system prompt.

## Delivery

The generated skill was regenerated from this version (`SKILL.md`, and the
section files for sections 1, 15 and 19 changed). `scripts/skill-src/` needed
no change: no section was added.

## Candidates left open

C57 (characterization tests before refactoring), C59 (pull request
description discipline), C60 (schema-derived types and clients) and C61
(N+1 and memory-growth detection) are "To investigate" in
`work-in-progress/TopicCandidates.md`: their evidence is weak, correlational
or partly unverified, and each says what must be settled first.
