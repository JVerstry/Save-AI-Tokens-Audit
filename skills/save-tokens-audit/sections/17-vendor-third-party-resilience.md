17. VENDOR & THIRD-PARTY RESILIENCE AUDIT
------------------------------------------
Evaluate whether the project degrades gracefully when external services fail.

- For every external API called at runtime (geolocation, AI completions,
  payment rails, analytics, content delivery), is there an explicit fallback
  or graceful degradation path? A missing fallback means an external outage
  takes down the application path that depends on it.
- Is data from external APIs cached locally where the data is stable enough
  to permit it? Unnecessary network roundtrips are both a latency risk and a
  single point of failure.
- Are downstream API timeouts capped explicitly? An uncapped timeout on an
  external call can stall or exhaust the server's request handling capacity.
- Are retry strategies defined, with backoff and circuit-breaker behaviour
  for services that may be transiently unavailable?
