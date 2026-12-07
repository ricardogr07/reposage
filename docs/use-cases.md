# Use Cases

## Descriptive audit

Run `reposage report` on a repo to get a human-readable breakdown: languages
and frameworks detected, dependency summary, architecture guess, and a
quality checklist (tests, docs, CI, packaging, lint, typing). Useful before
onboarding to an unfamiliar codebase, or as an attached artifact in a PR.

Pass `--agent-file AGENTS.md` to also write an agent-actionable brief, so a
coding agent gets repo context without reading the whole tree first.

## Six Standards grading

`reposage audit` grades a repo 0-6 against six production-readiness
standards, useful as a CI gate (`--fail-under N`) or a one-off health check:

0. **Reproducible**: pinned environment, lockfile, seeded determinism.
1. **Legible**: readable structure, naming, docstring coverage.
2. **Structured**: clear layering, externalized configuration (no secrets in source).
3. **Proven**: a real test suite asserts behavior and gates model quality.
4. **Shipped**: a deploy path, isolated environment, gated CI/CD.
5. **Accountable**: meaningful history, ownership, observability.

### Data science / ML repositories

The Six Standards engine is DS/ML-aware: Python files are classified by role
(`training`, `serving`, `pipeline`, `data`, `test`, `other`) using path
tokens, imports, and optional config globs. Several checks change behavior
based on roles, for example a repo with no trained model gets "not
applicable" instead of a fail on the model-quality gate. See the
[GitHub repository](https://github.com/ricardogr07/reposage) README for the
full breakdown and how to pin misclassified files.

## CI integration

![GitHub Actions checks out the repository, sets up Python, runs RepoSage, and produces a report or grade.](ci.svg)

Add `.github/workflows/reposage.yml` to generate a report and a Six Standards grade:

```yaml
name: RepoSage
on: [push, pull_request, workflow_dispatch]
permissions:
  contents: read
jobs:
  audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - uses: actions/setup-python@v5
        with:
          python-version: '3.12'
      - uses: ricardogr07/reposage@v0.4.0
        with:
          version: '0.4.0'
          output: reposage-report.md
      - uses: actions/upload-artifact@v4
        with:
          name: reposage-report
          path: reposage-report.md
      - uses: ricardogr07/reposage/ds-audit@v0.4.0
        with:
          version: '0.4.0'
          fail-under: '4'
```

The report is available as a workflow artifact. `ds-audit` writes annotations and a grade card to the job summary; `fail-under: '4'` fails the job when the grade is below 4 out of 6. Full history makes history checks meaningful. For stronger supply-chain reproducibility, pin action references to reviewed commit SHAs. Subprocess checks are disabled by default.

### Portfolio example

The [RepoSage portfolio case study](https://ricardogr07.github.io/projects/reposage/) describes using repository audits across a portfolio and assessing unfamiliar projects.

## Remote MCP server

RepoSage also ships as a FastMCP server exposing `audit_repository` and
`audit_standards` as remote tools, so an MCP-aware agent can audit a repo by
URL without a local clone. See [Architecture](architecture.md#deployment-optional)
for the deploy path.
