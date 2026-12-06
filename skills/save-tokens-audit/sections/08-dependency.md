8. DEPENDENCY AUDIT
--------------------
Review all dependencies: runtime, build-time, and development.

- Are there unused dependencies that can be removed?
- Are there duplicated dependencies serving the same purpose?
- Are there abandoned or unmaintained packages (no releases in 12+ months,
  open critical issues)?
- Are there dependencies that could be replaced by native platform APIs at
  low cost?
- Is the distinction between runtime and build-time dependencies clear and
  correct? Build-time dependencies do not ship to users; misclassifying them
  inflates bundle size.
- Is there a policy for evaluating new dependencies before adding them?
