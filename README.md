# `project-template`

Public, pure static one-shot [Copier](https://copier.readthedocs.io/) scaffolder for Python repositories (`t-silvers/project-template`).

## Usage

Generate a new repository in one shot (no `.copier-answers.yml` and no ongoing `copier update` coupling—post-creation, the repository owns its own files):

```sh
copier copy gh:t-silvers/project-template <dest>
```

Non-interactive minimal utility or prototype (`micro` profile, default):

```sh
copier copy --defaults gh:t-silvers/project-template <dest> -d project_name="Bus Arrival" -d profile=micro
```

Non-interactive hosted/multi-module Python project (`standard` profile):

```sh
copier copy --defaults gh:t-silvers/project-template <dest> -d project_name="My Project" -d profile=standard
```

## Questions

| Question       | Default        | Description                                                                                                           |
| :------------- | :------------- | :-------------------------------------------------------------------------------------------------------------------- |
| `project_name` | _(required)_   | Human-readable single-line project name                                                                               |
| `project_slug` | _(kebab-case)_ | Repository and distribution slug                                                                                      |
| `package_name` | _(snake_case)_ | Python import package name under `src/` (auto-prefixes digit-leading names with `pkg_`)                               |
| `description`  | `""`           | Short single-line project description                                                                                 |
| `profile`      | `micro`        | `micro` (lean local/OSS Python project) or `standard` (adds `ARCHITECTURE.md`, GitHub CI, Renovate, `.gitattributes`) |

## Day-0 Onboarding Checklist

1. Ensure `<dest>` does not already exist (or is empty), then render the template: `copier copy gh:t-silvers/project-template <dest>`
2. Initialize Git and trust tools: `cd <dest> && git init && mise trust && mise install`
3. Generate `uv.lock` and sync `.venv`: `uv lock && uv sync --locked`
4. Verify local-equals-CI checks are green before writing feature code: `task check` (Ruff 0.17 checks Python/notebooks/`pyproject.toml` and formats Python code fences in Markdown; `ty` checks types; `check-jsonschema` validates `Taskfile.yml` and `renovate.json`)

> [!NOTE]
> Generated (`standard` profile) `.github/workflows/ci.yml` and `renovate.json` reference the public [`t-silvers/github-actions`](https://github.com/t-silvers/github-actions) workflows and Renovate preset (which configures `Europe/Berlin` timezone and first-party `t-silvers/*` rules). External adopters can swap or inline those references as needed. Agent tooling (`AGENTS.md`, OpenSpec, APM skills) is intentionally omitted from the template—prefer global/workspace skill installation and add repo-local files ad-hoc only when warranted.

## Layout & Invariants

- [`copier.yml`](copier.yml) — Template questions (pure static rendering; zero `_tasks`, `_jinja_extensions`, `_migrations`, or `.copier-answers.yml`).
- `template/` — Static Jinja template tree (`micro` and `standard` Python 3.14 + `uv` + `ruff` + `ty` + `pytest` + direct-command `Taskfile.yml`).
- [`.github/workflows/ci.yml`](.github/workflows/ci.yml) — Reusable CI plus `micro` / `standard` smoke matrix.

## Verification

```sh
# Format tracked files and mise.toml
task format

# Run full offline lint checks
task check

# Smoke-test both micro and standard profiles end-to-end
task smoke
```
