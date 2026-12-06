---
name: save-tokens-audit
description: Audit a project for AI token waste and rework risk and return ROI-ranked recommendations. Run only when the user asks for the Save Tokens audit.
disable-model-invocation: true
argument-hint: "[project path] [sections N-M | N,M | names]"
---

# Save Tokens audit (prompt version {{VERSION}})

Generated from `Save Tokens Audit v{{VERSION}}.txt` by `scripts/build-skill.sh`. Do not edit these files: change the source prompt and regenerate.

The audit prompt is split so that sections that do not apply are never loaded. This file holds the role, the audit sequence, the section index and the output rules. Each of the {{COUNT}} audit sections is its own file under `sections/`.

How to run it:

1. Read the argument. A path names the project to audit; with none, audit the current directory. If the path does not exist, stop and say so. The word `sections` followed by numbers, ranges or section names from the index limits the audit to those sections: `sections 2-5`, `sections 1,10`, `sections skills security`. A name matches, case-insensitively, every section whose display name contains it. Items are separated by commas, spaces or ranges and may be mixed. A number outside the index or a name that matches nothing is not guessed: ask one focused question, or if nobody can answer (an unattended run) drop that item and say so at the top of the output. If no valid item remains, stop and say so instead of widening the scope to the whole audit. A name that matches several sections includes all of them, and the output says which. With no scope, audit every section. When the scope is limited, say so at the top of the output; the scope also overrides an "Always" in the index, so a section outside it stays unread.
2. Go through the section index in order. Skip a section outside the requested scope without reading it. For each remaining section, check its "Read when" line against the project's file listing and configuration (a quick look, not a deep read). If the condition is met, read the section file in full and evaluate the project against it. If it is plainly not met, skip the file and record why. Read a section you could not settle only when that quick look leaves the question genuinely open.
3. Section 1 asks for a verdict per check, using PRESENT, PARTIAL, MISSING, N/A or UNKNOWN. Give those verdicts as a compact block after the recommendation dependencies, so the ranked recommendations stay the main deliverable. When section 1 is outside the scope and unread, still use the same five values for the checks of the sections you did read. Then keep a section ledger covering the whole index: one line per section, READ, or SKIPPED with a one-line reason (not applicable, or out of scope). The ledger is the very last element of the output. If nobody can confirm which risks the project accepts, list the ACCEPTED RISK items as proposed rather than recorded.
4. The parallel execution option below is worth proposing only for a large project, roughly more than fifty source files, judged from the file listing before triage; otherwise say in one line that you did not propose it. If the user accepts it, give each worker only the section files it owns, plus the role and the output rules.

The text from ROLE & CONSTRAINTS to the end of AUDIT SEQUENCE, and from FINAL OUTPUT FORMAT onward, is copied verbatim from the prompt.
