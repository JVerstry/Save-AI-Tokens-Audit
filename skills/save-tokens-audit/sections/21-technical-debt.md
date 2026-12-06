21. TECHNICAL DEBT AUDIT
-------------------------
Evaluate accumulated debt that is known but deferred.

- Are TODO and FIXME comments tracked, or scattered informally through the
  codebase with no resolution process?
- Are deprecated modules or patterns still referenced?
- Are temporary workarounds documented with the conditions under which they
  should be removed?
- Are there known bottlenecks deferred for later that will require structural
  changes at scale?

For each identified debt item, note: current impact, future risk if left
unaddressed, and whether the agent is likely to encounter it during normal
work. Debt items the agent will encounter without knowing they are intentional
are a token risk — the agent will investigate, attempt to fix, or work around
them incorrectly.
