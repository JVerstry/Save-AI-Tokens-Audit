23. AI-SPECIFIC RISK AUDIT
---------------------------
Evaluate risks that are specific to AI-assisted development workflows.

- Are there multiple AI configuration files that could produce conflicting
  guidance (e.g. CLAUDE.md plus .cursor/rules plus Copilot instructions)?
  Conflicting configurations produce unpredictable agent behaviour.
- Is AI-generated code distinguishable from reviewed code in the version
  history? Is there a human review gate before AI-generated changes reach
  production?
- Are AI-generated tests reviewed? An unreviewed AI-generated test can silently
  encode incorrect assumptions, producing false coverage.
- Are AI-generated documentation updates reviewed? Hallucinated documentation
  is more dangerous than missing documentation because it is trusted.
- Is there a risk of context drift — a situation where the agent's
  understanding of the codebase diverges from reality over a long session,
  producing recommendations based on an outdated internal model? Check whether
  the project has mechanisms to reset or verify context (e.g. re-reading key
  files at session start, Graphify refresh hooks).
- Are prompt artifacts (CLAUDE.md, system prompts, task descriptions)
  version-controlled alongside the code they govern?
