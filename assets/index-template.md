# Model A/B tests

Each report here records one change built twice from the same brief and base commit, by two Claude
models working in parallel on their own branches. Both results were measured with the same checks, and
a person picked the winner. The reports are kept so that we can see, over time, which models do best on
which kind of task, across repos. Each one is a single sample, so read them together, not one at a
time. Results traced to an upstream miss (incomplete input or an unclear plan) are marked: they don't
separate the models.

Each report's YAML frontmatter holds the figures in a form you can parse. Folders:
`<repo>/<YYYY-MM-DD>-<slug>/` holds `report.md`, `issue.md` and `pr-body.md`; a batch also has
`<repo>/<YYYY-MM-DD>-batch-<name>.md`.

| Date | Repo | Task | Issue | Type | A | B | Winner | PR | Report |
|---|---|---|---|---|---|---|---|---|---|
