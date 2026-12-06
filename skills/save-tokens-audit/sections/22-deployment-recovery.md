22. DEPLOYMENT & RECOVERY AUDIT
---------------------------------
Evaluate operational resilience and the ability to recover from failures.

- Is rollback documented and executable quickly? Can the previous version be
  restored without manual intervention?
- Are builds hermetic — do they reproduce identically given the same inputs,
  on any machine, at any point in time? A hermetic build eliminates "works on
  my machine" as a failure category: if the build is deterministic, a broken
  production deploy is always recoverable to a known-good artifact, and
  debugging environment differences is structurally impossible. Evaluate
  whether: dependency resolution is pinned (lockfiles committed and honoured);
  build-time environment variables are explicit rather than implicitly inherited
  from the host; and the exact binary contents of each release are known and
  traceable. Release branches should receive changes via cherry-pick rather
  than merge, so the release content is always explicit.
- Is the zero-downtime deployment strategy chosen, documented, and tested
  under realistic load before it is needed in a real incident? The available
  patterns — blue-green (two identical environments, instant cutover), canary
  (progressive traffic shift with metric-gated promotion), and rolling restart
  (sequential instance replacement) — have different complexity, cost, and
  rollback characteristics. The right choice depends on the project's
  infrastructure, but the worst choice is an undocumented default. Evaluate
  whether the strategy is: explicitly chosen rather than inherited from a
  platform default; documented with its rollback procedure; and exercised in
  staging under load before a production incident makes it necessary.
- Is configuration separated from code (environment variables, not hardcoded
  values)?
- Are backup restoration procedures tested, or only assumed to work?
- What is the Recovery Time Objective (RTO) — how long can the application
  be down before it causes irreversible damage?
- What is the Recovery Point Objective (RPO) — how much data loss is
  acceptable?
- Does the project use feature flags to decouple feature release from code
  deployment? Flags allow a feature to be deployed but not yet visible,
  validated with a subset of users before full rollout, and disabled
  instantly without a redeployment if it causes problems. Research consistently
  finds that a significant fraction of fully-built features deliver zero or
  negative user value when measured; flags make it cheap to find this out
  before the full investment is sunk. Evaluate whether: a feature flag
  strategy exists (not ad-hoc per-feature); flags have a documented owner
  and retirement policy (flags that are never removed accumulate as dead code);
  and controlled experiments (A/B tests, canary exposure) are used to
  validate user impact before full rollout.
- Is there a documented incident response procedure?
- Are postmortems conducted after significant incidents? A strong postmortem
  process has four properties: it is triggered by predetermined criteria
  (user-visible downtime above a threshold, data loss of any amount, on-call
  escalation, or resolution time exceeding a limit) rather than left to
  individual discretion; it focuses on systemic causes and process gaps rather
  than individual blame (blameless postmortems produce more honest accounts
  of what happened and therefore better preventive action); findings are
  distributed organisation-wide rather than siloed to the team that experienced
  the incident; and action items are tracked to closure. The absence of
  blameless postmortems does not mean incidents are handled well — it means
  the same incidents recur because the systemic causes are never surfaced.
