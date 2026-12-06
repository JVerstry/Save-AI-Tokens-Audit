19. COST AUDIT
---------------
Evaluate the financial sustainability of the project's architecture.

- What are the current monthly costs by category: compute, storage, bandwidth,
  CDN, API calls, AI/LLM usage, third-party services?
- Which costs scale linearly with traffic or data volume?
- Which costs have non-linear scaling behaviour? These are the structural risks.
- What does the cost profile look like at 10x current load? At 100x?
- Are there any services with per-request pricing that could be replaced by
  build-time computation at negligible cost?
- Is there an alerting threshold defined for unexpected cost spikes?
- Is there a documented strategy assigning specific model tiers (e.g. frontier
  vs. efficient models) to specific task categories — architecture decisions,
  routine edits, browser interaction, batch processing? Using a frontier model
  for every task regardless of complexity is a direct and measurable cost
  inefficiency. The assignment strategy should be explicit, not left to default
  tool settings.
- Is the prompt-cache lifetime chosen deliberately for each workload, from the
  real gap between requests, rather than left at the vendor default? (Skip
  this bullet and the next for a project that makes no model API calls and
  runs no scheduled or background agent jobs.) A longer
  lifetime usually carries a higher write price and pays off only when
  requests are spaced beyond the short one; a scheduled job, polling loop, or
  background check-in that fires just after the lifetime ends turns every
  cache read into a full re-write. Do batch or offline jobs that share a
  prefix write it once before the rest are submitted, and does the cost model
  include the vendor's write premium and read discount instead of one flat
  input price? Sub-agents and background workers often default to a shorter
  lifetime than the main session: was that chosen?
- Does the project measure whether caching works — the cache read and cache
  creation (or cached) token counts the vendor reports with each response,
  tracked as a hit ratio over time? A response that reports zero cached
  tokens was not served from the cache, and no error says so, so without
  measurement a broken prefix is invisible. For parallel agents or workers
  that share a prefix, is one request started and allowed to begin responding
  before its siblings are released, since a cache entry usually becomes
  available only once the first response begins? Do the siblings share the
  same model, effort, tools, and system prompt, or do small per-agent
  differences prevent any sharing?
