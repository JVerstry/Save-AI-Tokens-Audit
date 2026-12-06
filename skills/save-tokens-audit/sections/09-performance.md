9. PERFORMANCE AUDIT
---------------------
Evaluate whether the project has an explicit performance strategy.

- Is there a defined performance budget for JavaScript, CSS, and total page
  weight?
- Are Core Web Vitals (LCP, CLS, INP) measured and tracked?
- Are images and static assets optimized at build time?
- Is code splitting implemented where payload size justifies it?
- Is lazy loading applied to non-critical resources?
- Is hydration minimized? Static HTML should be preferred over client-side
  rendering where interactivity is not required.
- Are expensive computations deferred to build time or server-side where
  possible?
- Identify any non-obvious quadratic cost curves: operations whose cost grows
  faster than linearly with data size or traffic. These are the failure modes
  that appear only at scale.
- Is performance optimisation based on measurement, or on assumptions? Check
  for profiling results, Lighthouse reports, or equivalent evidence. Optimised
  code without a corresponding measurement is a red flag — it may be optimising
  the wrong thing and the complexity it introduces will cost tokens to maintain.
