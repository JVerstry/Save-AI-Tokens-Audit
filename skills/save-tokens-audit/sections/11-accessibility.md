11. ACCESSIBILITY AUDIT
------------------------
Evaluate whether the project meets baseline accessibility requirements.

- Is semantic HTML used throughout, or are div-soup patterns present?
- Do interactive elements have accessible labels (aria-label, aria-labelledby,
  or visible text)?
- Is keyboard navigation supported for all interactive flows?
- Is color contrast compliant with WCAG AA (4.5:1 for normal text)?
- Are images given meaningful alt text?
- Is there an automated accessibility check in the build or test pipeline
  (axe-core, Lighthouse, or equivalent)?
- What WCAG level is the project targeting, and is that target documented?
