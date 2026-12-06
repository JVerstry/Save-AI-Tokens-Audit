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
