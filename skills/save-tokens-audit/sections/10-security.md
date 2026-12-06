10. SECURITY AUDIT
-------------------
Identify security concerns proportional to the project's exposure.

- Are secrets, API keys, or credentials present in any committed file?
- Is user input validated and sanitized before use?
- Are dependencies scanned for known vulnerabilities (npm audit, pip-audit,
  or equivalent)?
- Are authentication and authorization mechanisms present where required?
- Are HTTPS, CORS, and CSP headers configured correctly for the deployment
  target?
- Is there a process for rotating credentials and responding to dependency
  vulnerabilities?
- Are boundaries defined for what the AI agent is permitted to modify? Check
  whether file paths, directories, and system resources accessible to the agent
  are explicitly scoped: which paths are writable versus read-only; whether
  network access is permitted from agent-executed scripts; whether sensitive
  paths (authentication code, payment flows, migration files, secrets
  management) are declared off-limits. An implicit policy of "everything is
  allowed" is not a policy — it is an unreviewed default that a single
  misdirected agent action can exploit.
- Is a Software Bill of Materials (SBOM) generated and maintained for the
  project? An SBOM lists all components (direct and transitive dependencies)
  with their origin metadata and versions. When a new CVE is published, a
  project with an SBOM can answer "are we affected?" in seconds rather than
  hours of dependency graph traversal. For projects that ship software to
  others, an SBOM is increasingly a compliance requirement. Evaluate whether
  SBOM generation is automated (e.g., via Syft, CycloneDX, or equivalent) and
  whether the output is kept current rather than produced once and forgotten.
- Is there a published vulnerability disclosure policy? At minimum: a contact
  address or security.txt file where researchers can report issues, a
  documented response SLA (industry standard is 90 days to patch), and an
  internal triage process. For projects that handle user data or run in other
  organisations' infrastructure, a missing disclosure policy is both a trust
  problem and a practical risk — undisclosed vulnerabilities do not wait for
  the maintainer to notice them. Even projects with no formal security team
  benefit from a one-page policy that acknowledges reports and sets expectations.
