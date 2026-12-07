# RepoSage

RepoSage is an AI-assisted repository analysis tool that produces a structured
technical audit of a codebase. Static extraction comes first: no API calls,
no network, no runtime dependencies unless you explicitly ask for AI
enrichment.

[:fontawesome-brands-github: GitHub repository](https://github.com/ricardogr07/reposage){ .md-button }
[:fontawesome-brands-python: PyPI package](https://pypi.org/project/reposage/){ .md-button }

## What it does

- **Descriptive report** (`reposage report`): language breakdown, dependency
  summary, architecture guess, quality checklist, risk hotspots.
- **Six Standards audit** (`reposage audit`): grades a repo 0-6 against the
  Six Standards of production-grade code, see [Use Cases](use-cases.md).
- **Optional AI enrichment**: module roles, technical-debt items, and top-5
  improvements, only when you pass `--enrich`.

See [Quickstart](quickstart.md) to install and run it, or
[Architecture](architecture.md) for the package layout and data flow.
