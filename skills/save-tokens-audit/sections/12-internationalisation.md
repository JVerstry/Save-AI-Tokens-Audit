12. INTERNATIONALISATION AUDIT
-------------------------------
Evaluate whether the project can be localized without structural rework. Text
embedded in components during initial development is the most expensive
technical debt to remediate later; retrofitting i18n into a mature codebase
typically costs more than implementing it correctly from the start.

- Text externalisation: are all user-facing strings in translation files, or
  are they hardcoded in components? Check templates, error messages, validation
  feedback, email bodies, and any server-rendered content.
- Translation architecture: is there a consistent key convention? Are
  translation files versioned with the code? Is a fallback language defined?
- URL and routing strategy: are URLs language-aware where SEO is relevant?
  Evaluate the chosen strategy (path-based e.g. /fr/page/, subdomain e.g.
  fr.site.com, or ccTLD e.g. site.fr) and whether the choice is documented
  with a rationale. Path-based localisation is the hardest to retrofit later;
  the other approaches are easier to add incrementally but have different
  SEO tradeoffs.
- SEO metadata localisation: are hreflang annotations present? Are OpenGraph
  tags localised? Does the sitemap include alternate-language entries? Are
  Schema.org fields language-aware?
- Locale-sensitive formatting: are dates, times, currencies, and numbers
  formatted via locale-aware APIs (Intl.DateTimeFormat, Intl.NumberFormat)
  rather than hardcoded patterns?
- RTL support: if Arabic, Hebrew, Persian, or Urdu markets are plausible, does
  the CSS architecture support directional switching? Retrofitting RTL into a
  fixed-direction layout is expensive.
- AI-generated content workflows: if the project uses LLM-generated content,
  is the generation pipeline language-parameterised? Generating in one language
  and translating is structurally different from generating natively in each
  target language. Both approaches have different quality and cost profiles and
  the choice should be documented before scaling.
- Validation and error messages: are form validation messages and API error
  responses translatable? These are frequently forgotten.
