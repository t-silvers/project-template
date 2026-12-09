# `project-template`

Public, pure static one-shot [Copier](https://copier.readthedocs.io/) scaffolder (`t-silvers/project-template`) housing reusable Python and framework templates under `templates/`.

## Usage

Generate a new project in one shot (no `.copier-answers.yml` and no ongoing `copier update` coupling—post-creation, the project owns its own files):

```sh
copier copy gh:t-silvers/project-template <dest>
```

Minimal Python utility or library (`template=python`, `profile=micro`, default):

```sh
copier copy --defaults gh:t-silvers/project-template <dest> -d project_name="Bus Arrival"
```

Hosted/multi-module Python project (`template=python`, `profile=standard`):

```sh
copier copy --defaults gh:t-silvers/project-template <dest> -d project_name="My Project" -d profile=standard
```

Standalone OSS `dlt` extract-load project (`template=dlt`):

```sh
copier copy --defaults gh:t-silvers/project-template <dest> -d template=dlt -d project_name="Xena Extract Load"
```

## Questions

| Question        | Default        | Scope    | Description                                                                                                           |
| :-------------- | :------------- | :------- | :-------------------------------------------------------------------------------------------------------------------- |
| `template`      | `python`       | all      | `python` (general Python package) or `dlt` (standalone OSS `dlt` extract-load project)                                |
| `project_name`  | _(required)_   | all      | Human-readable single-line project name                                                                               |
| `project_slug`  | _(kebab-case)_ | all      | Repository and distribution slug                                                                                      |
| `description`   | `""`           | all      | Short single-line project description                                                                                 |
| `package_name`  | _(snake_case)_ | `python` | Python import package name under `src/` (auto-prefixes digit-leading names with `pkg_`)                               |
| `profile`       | `micro`        | `python` | `micro` (lean local/OSS Python project) or `standard` (adds `ARCHITECTURE.md`, GitHub CI, Renovate, `.gitattributes`) |
| `pipeline_name` | _(snake_case)_ | `dlt`    | Default `dlt` pipeline name                                                                                           |
| `dataset_name`  | `raw`          | `dlt`    | Default destination dataset/schema name (must differ from DuckDB stems `warehouse`/`dev`)                             |

## Day-0 Onboarding Checklist

1. Ensure `<dest>` does not already exist (or is empty), then render the template: `copier copy gh:t-silvers/project-template <dest>`
2. Initialize Git and trust tools: `cd <dest> && git init && mise trust && mise install`
3. Generate `uv.lock` and sync `.venv`: `uv lock && uv sync --locked`
4. Verify local-equals-CI checks are green before writing feature code: `task check`

> [!NOTE]
> Generated (`standard` profile) `.github/workflows/ci.yml` and `renovate.json` reference the public [`t-silvers/github-actions`](https://github.com/t-silvers/github-actions) workflows and Renovate preset. Agent tooling (`AGENTS.md`, OpenSpec, APM skills) is intentionally omitted from all templates—prefer global/workspace skill installation and add repo-local files ad-hoc only when warranted.

## Layout & Invariants

- [`copier.yml`](copier.yml) — Template selector (`_subdirectory: 'templates/{{ template }}'`) and questions (pure static rendering; zero `_tasks`, `_jinja_extensions`, `_migrations`, or `.copier-answers.yml`).
- `templates/python/` — General Python 3.14 (`micro` and `standard`) + `uv` + `ruff` + `ty` + `pytest` + direct-command `Taskfile.yml`.
- `templates/dlt/` — Standalone OSS `dlt` extract-load project (`mise.toml` `DATA_DIR` anchor, `.dlt/config.toml` + `secrets.toml.example`, runnable `pipeline.py`, `sources/`, Stage 1 plumbing smoke test).
- [`.github/workflows/ci.yml`](.github/workflows/ci.yml) — Reusable CI plus `micro` / `standard` / `dlt` smoke matrix.

## Verification

```sh
# Format tracked files and mise.toml
task format

# Run full offline lint checks
task check

# Smoke-test micro, standard, and dlt targets end-to-end
task smoke
```
