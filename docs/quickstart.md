# Quickstart

## Install

```bash
pip install reposage
```

## Descriptive report

```bash
# Human-readable Markdown report (stdout)
reposage run /path/to/repo

# Explicit format and file output
reposage report /path/to/repo --format markdown --output audit.md
reposage report /path/to/repo --format json --output audit.json

# With AI enrichment (module roles, debt items, top-5 improvements)
pip install 'reposage[ai]'
ANTHROPIC_API_KEY=sk-ant-... reposage report /path/to/repo --enrich
```

Three optional extras, each a separate flag, so the base scan stays
dependency-free unless you ask for them:

```bash
# Agent-actionable brief, e.g. for AGENTS.md or CLAUDE.md
reposage report PATH --agent-file AGENTS.md

# Security and quality tool integrations (pip-audit, bandit, ruff, npm audit, eslint)
# Each tool must already be installed; missing ones are skipped, not errors.
reposage report PATH --security

# Python public API surface and breaking-change detection
reposage report PATH --api-surface
```

## Six Standards audit

```bash
# Markdown grade card (stdout)
reposage audit .

# Machine-readable JSON, or GitHub Actions annotations in CI
reposage audit . --format json
reposage audit . --format github --fail-under 4

# Allow checks that shell out (runs your test suite, etc.)
reposage audit . --run-subprocess-checks
```

See [Use Cases](use-cases.md) for what each Standard checks, and the
[GitHub repository](https://github.com/ricardogr07/reposage) README for the
full CLI reference and the `ds-audit` GitHub Action.
