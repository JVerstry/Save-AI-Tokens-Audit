14. DATA MIGRATION & SEEDING AUDIT
------------------------------------
Evaluate how data schemas and baseline application state evolve over time.

- Are database schema modifications or data mutations version-controlled via
  idempotent migration scripts, or are they executed manually against live state?
  Manual mutations are unauditable and irreproducible.
- Is there a deterministic data-seeding pipeline for local development? Can a
  fresh environment be fully spun up and populated with a single command?
  Environments that cannot be spun up cleanly force developers to work against
  incomplete local state, producing bugs that are difficult for an agent to
  reproduce or diagnose.
- If the project relies on heavy static dataset files (geographic lookups,
  ephemeris data, lexicons), is the extraction and compilation process fully
  automated and reproducible? Manually managed datasets require agents to
  work around inconsistencies rather than trusting the data source.
