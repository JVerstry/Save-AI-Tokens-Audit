6. TECHNOLOGY STACK AUDIT
--------------------------
Identify all languages, frameworks, runtimes, and bundlers in use. Read package
manifests, lockfiles, and build configuration files.

- Is the runtime version pinned and documented?
- Are framework choices proportional to project size and complexity?
- Are there configuration files that reference machine-specific paths or
  environment variables that would break on a different machine?
- Is the technology stack documented anywhere (README, CLAUDE.md, ADRs)?
  Undocumented stack choices force the agent to infer the environment from
  file inspection on every session, consuming tokens that a README would save.
