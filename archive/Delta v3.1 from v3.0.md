# Delta: v3.1 ← v3.0

Net: +0 lines (1847 → 1847). The prompt text is unchanged: only the version
header on line 3 differs. v3.1 is a point release for a change of delivery,
not of content: the prompt can now also be run as a Claude Code skill.

## Delivery — Claude Code skill *(new)*

- **`/save-tokens-audit`**: a skill generated from this prompt by
  `scripts/build-skill.sh` into `skills/save-tokens-audit/`. `SKILL.md` holds
  the role, the audit sequence, a section index with a "Read when" condition
  per section, and the output rules. Each of the 25 audit sections is its own
  file under `sections/`, so a section that does not apply to a project is
  never loaded. The `.txt` prompt stays the canonical, portable source and
  still works in any AI tool; the skill only works where `SKILL.md` skills do.
- **Scoped runs**: the argument can name the project and limit the audit
  (`/save-tokens-audit sections 2-5`, `sections skills security`), which gives
  partial re-runs without a separate skill per section.
- **Section ledger and verdict block**: the skill's output ends with a ledger
  (every section READ, or SKIPPED with a reason) and carries section 1's
  per-check verdicts after the recommendation dependencies.
- **Safety**: the build verifies that every section file is a verbatim copy of
  the prompt, fails unless `scripts/skill-src/triggers.txt` has exactly one
  line per section, and `--check` fails when the committed skill is stale.
  The skill is user-invoked only (`disable-model-invocation: true`).

## Testing the skill before release

Run by agents acting as the skill, read-only, on this repository and on a
code-heavy Node project:

- Mechanics held: scope honoured, every section accounted for in the ledger,
  ledger last, section files opened only as instructed.
- The first run read 14 of 25 sections on this docs-only repository because
  several "Read when" lines could not be decided from a file listing
  ("session history", "running service", "beyond trivial scripts"). Those
  lines now name checkable evidence; the same run read 10 afterwards, with
  every skip justified.
- Scope edge cases (unknown or ambiguous section name, number outside the
  index, missing path, "Always" section outside the scope) are now specified.

## Findings left for later (candidates, not edits)

- The parallel-execution option says "if the project is large enough" with no
  threshold, and "ask one question" does not say what to do in an unattended
  run. The skill's run instructions supply both; the prompt text itself was
  not changed, so these are open for a future version.
- Section 1's "mark UNKNOWN, not MISSING when evidence is absent" and its
  per-check "PRESENT, PARTIAL or MISSING" vocabulary conflict for checks that
  do not apply to a docs-only repository.
