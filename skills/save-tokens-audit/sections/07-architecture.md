7. ARCHITECTURE AUDIT
----------------------
Evaluate whether the structural complexity of the codebase is proportional to
its actual scope.

- Are abstractions justified, or does the project have unnecessary layering?
  (Service → repository → adapter → interface → implementation → helper is a
  common AI-generated anti-pattern for projects with two pages.) Unnecessary
  layers expand the surface area the agent must navigate.
- Is the separation of concerns clear and documented?
- Are architectural decisions recorded anywhere? If a non-obvious choice was
  made, is there a rationale? Non-obvious choices include: unconventional
  bundler configuration, manual workarounds for framework limitations, and
  deliberate deviations from standard patterns. Undocumented non-obvious choices
  cause agents to "fix" intentional behaviour, requiring correction sessions.
- Is there a Ubiquitous Language — a shared vocabulary that maps identically
  across domain concepts, code identifiers, test names, and documentation? When
  the same concept carries different names in the domain model vs. the code vs.
  the tests, translation overhead compounds across every session. An agent
  navigating a codebase where "user", "account", "member", and "principal" refer
  to the same thing must reconstruct the mapping from first principles each time.
  Consistent naming across all surfaces eliminates this entirely.
- Is there a defined error handling strategy, or does the code assume the
  happy path throughout? Silent failures and missing degradation paths are a
  specific AI code smell — the absence of a catch block is not the same as
  a deliberate decision to let errors propagate.
- Is client-side execution justified for each computation, or are expensive
  operations running in the browser when they could run at build time or on
  the server?
- Are global modules stateless? In SSG/SSR hybrid applications, global mutable
  state in shared modules can leak between requests in concurrent server
  contexts. Check that no module-level variables accumulate state across
  requests. Bugs of this type are difficult to reproduce and expensive to
  diagnose.
- Does the system degrade gracefully under overload rather than failing hard?
  Specifically: are there per-client or per-task quotas that isolate noisy
  neighbors so one misbehaving consumer cannot degrade the experience for
  others? Does the system return reduced-quality responses when capacity is
  constrained, rather than returning errors? And do clients implement adaptive
  throttling based on rejection signals from the server, rather than retrying
  at full rate? A system with no overload strategy converts a partial capacity
  problem into a total outage — and diagnosing a cascading failure is
  significantly more expensive in both engineer time and AI tokens than
  diagnosing a contained one.
- [Conditional — stateful backends] Is the database strategy documented?
  Specifically: replication model (primary-replica vs. multi-primary), read
  replica usage, partitioning approach (federation vs. sharding by key vs.
  range), and caching update pattern (cache-aside vs. write-through vs.
  write-behind). Wrong choices in these areas manifest as performance
  pathologies only at scale — but they are structurally expensive to change
  once data is in production. If the project does not yet have a stateful
  backend beyond a simple key-value store, mark as N/A.
- [Conditional — growth ambitions] Are capacity estimates documented alongside
  the architecture? Back-of-envelope calculations for expected peak load,
  storage growth rate, and network bandwidth should be explicit and dated.
  Scale assumptions that exist only in someone's head cannot be verified by an
  agent, reviewed by a new team member, or re-evaluated when load patterns
  change. If the project has no growth targets, mark as N/A.
