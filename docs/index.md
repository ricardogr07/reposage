# RepoSage

RepoSage is an AI-assisted repository analysis tool that produces a structured
technical audit of a codebase. Static extraction comes first: no API calls,
no network, no runtime dependencies unless you explicitly ask for AI
enrichment.

## Quickstart

```bash
pip install reposage

# Human-readable Markdown report (stdout)
reposage run /path/to/repo

# Grade a repo 0-6 against the Six Standards of production-grade code
reposage audit /path/to/repo
```

## Where to go next

- [GitHub repository](https://github.com/ricardogr07/reposage): full README,
  CLI reference, GitHub Action usage.
- [Architecture](https://github.com/ricardogr07/reposage/blob/main/docs/architecture.md):
  package layout, data flow, and the optional Azure deploy path for the MCP
  server mode.
