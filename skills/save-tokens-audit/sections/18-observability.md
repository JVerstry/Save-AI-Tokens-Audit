18. OBSERVABILITY AUDIT
------------------------
Evaluate whether the project has production visibility.

Log emission:
- Is there structured logging? Are log levels used consistently?
- Does the application write logs as an unbuffered event stream to stdout/
  stderr — with routing, storage, and indexing delegated entirely to the
  execution environment (container runtime, systemd, Cloudflare, etc.)? An
  application that manages its own log files owns infrastructure it does not
  need to own, and makes log collection configuration-dependent rather than
  automatic. This is distinct from having structured log formats: the question
  here is whether the application knows where its logs go, or whether that is
  appropriately an environment concern.

Error reporting and alerting:
- Are errors captured and reported to an external service (Sentry, Datadog,
  or equivalent) in production?
- Does the alert system distinguish severity levels — page-worthy (wakes
  someone at 3am) vs. ticket-queue (reviewed next business day)? Are
  threshold rules paired with minimum-count guards so a single isolated
  failure on one machine does not trigger a page? Is alert context templated
  (job name, alert type, current value vs. threshold) so on-call engineers
  have orientation before they open a terminal? Alert fatigue — the state
  where engineers ignore pages because most are false positives — is one of
  the most expensive observability failures, both in engineer time and in
  the missed real incidents that get lost in the noise.

Service level objectives:
- Are SLOs defined using an explicit SLI → SLO → SLA structure: a measurable
  indicator (e.g. fraction of requests completing under 200ms), a target
  percentage (e.g. 99.5% over a 30-day window), and a consequence if the
  target is breached? Are latency SLOs expressed as percentiles (p95, p99)
  rather than averages? An average latency target is mathematically blind to
  tail latency — a 200ms average is consistent with 10% of users experiencing
  2-second loads.
- Is there an error budget derived from the SLO (the remaining tolerance before
  a breach)? Error budget decisions — whether to proceed with a risky deployment
  or pause for reliability work — should be data-driven, not political. A
  project without an error budget resolves deployment-vs-reliability debates
  with seniority rather than evidence.

Four Golden Signals:
- For user-facing systems, are the four core signals instrumented and
  dashboarded: Latency (time to serve requests, split between successful and
  failed), Traffic (requests per second or equivalent demand measure),
  Errors (rate of requests failing, distinguished by type), and Saturation
  (how "full" the service is — the resource most constrained: CPU, memory,
  I/O, queue depth)? These four signals form the minimum monitoring surface
  from which any user-visible problem can be diagnosed. A project that monitors
  ad-hoc metrics without these four is likely to have gaps at exactly the
  moment a problem needs fast root cause identification.

Health check endpoint:
- Is there a health check endpoint or equivalent for each service component?

Observability infrastructure portability:
- Is instrumentation written against the OpenTelemetry API rather than a
  vendor-specific SDK? OTel provides a single instrumentation layer for traces,
  metrics, and logs, with a shared context propagation model across all three
  pillars. Vendor-specific SDKs create lock-in: switching observability backend
  requires rewriting instrumentation code. OTel decouples the instrumentation
  from the backend — the exporter configuration changes, but the application
  code does not. Evaluate whether: the OTel API (not a vendor SDK) is used for
  all new instrumentation; context propagation is shared across traces, metrics,
  and logs; and zero-code auto-instrumentation agents cover the major frameworks
  in use (eliminating boilerplate from application code).

Production diagnosis readiness:
- How would a developer know production is broken before a user reports it?
- How would they identify the root cause once they know something is wrong?

Many projects have high test coverage and zero production visibility. Both
matter. An agent asked to debug a production issue without logs or metrics
must reconstruct what happened from first principles, which is expensive.
