# Starter Templates

## Plain-English Overview

These ready-to-adopt template files help a repository adopt `rbeauchamp/repo-standard` quickly without guessing file layouts, headings, or workflow permissions. Copy only the templates that match your declared profile in `.repo-standard.json`, replace placeholder repository identifiers, and validate before opening your first pull request.

## Available Templates

| Template File | Target Path in Adopting Repository | When to Copy |
| :--- | :--- | :--- |
| [`repo-standard.json`](repo-standard.json) | `.repo-standard.json` | Every managed repository |
| [`INTENT.md`](INTENT.md) | `INTENT.md` | All non-research repositories (`surface` != `research-mission`) |
| [`MISSION.md`](MISSION.md) | `MISSION.md` | Grand-challenge research repositories (`surface: research-mission`) |
| [`SECURITY.md`](SECURITY.md) | `SECURITY.md` | Public open-source repositories (`visibility: public-oss`) |
| [`pull_request_template.md`](pull_request_template.md) | `.github/pull_request_template.md` | Every managed repository (adjust first heading for `MISSION.md`) |
| [`ISSUE_TEMPLATE-config.yml`](ISSUE_TEMPLATE-config.yml) | `.github/ISSUE_TEMPLATE/config.yml` | Public open-source repositories (`visibility: public-oss`) |
| [`dependabot.yml`](dependabot.yml) | `.github/dependabot.yml` | Every repository with GitHub Actions workflows |
| [`auto-assign-issue.yml`](auto-assign-issue.yml) | `.github/workflows/auto-assign-issue.yml` | Every managed repository with GitHub Actions workflows |
| [`vandv.yaml`](vandv.yaml) | `.vandv.yaml` | Every code-bearing or schema-governed repository |
