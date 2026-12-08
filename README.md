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

Non-interactive multi-module app or structured research project (`standard` profile):

```sh
copier copy --defaults gh:t-silvers/project-template <dest> -d project_name="My Project" -d profile=standard -d include_apm=true
```

## Questions

| Question       | Default        | Description                                                                                            |
| :------------- | :------------- | :----------------------------------------------------------------------------------------------------- |
| `project_name` | _(required)_   | Human-readable single-line project name                                                                |
| `project_slug` | _(kebab-case)_ | Repository and distribution slug                                                                       |
| `package_name` | _(snake_case)_ | Python import package name under `src/` (auto-prefixes digit-leading names with `pkg_`)                |
| `description`  | `""`           | Short single-line project description                                                                  |
| `profile`      | `micro`        | `micro` (lean utility/prototype) or `standard` (adds `ARCHITECTURE.md`, OpenSpec, `docs/`, `renovate`) |
| `include_apm`  | `false`        | Include opt-in local `apm.yml` pointing at `t-silvers/agent-skills`                                    |

## Day-0 Onboarding Checklist

1. Ensure `<dest>` does not already exist (or is empty), then render the template: `copier copy gh:t-silvers/project-template <dest>`
2. Initialize Git and trust tools: `cd <dest> && git init && mise trust && mise install`
3. Generate `uv.lock` and sync `.venv`: `uv lock && uv sync --locked`
4. _(If `include_apm=true`)_ Uncomment or add domain bundles in `apm.yml` and run `apm install`
5. Verify local-equals-CI checks are green before writing feature code: `task check` (Ruff 0.17 checks Python/notebooks/`pyproject.toml` with its modern default ruleset and formats Python code fences in Markdown while excluding `.agents/` and `openspec/`; `ty` excludes `.agents/`, `openspec/`, and `docs/`)

> [!NOTE]
> Generated `.github/workflows/ci.yml` and (`standard` profile) `renovate.json` reference the public [`t-silvers/github-actions`](https://github.com/t-silvers/github-actions) workflows and Renovate preset (which configures `Europe/Berlin` timezone and first-party `t-silvers/*` rules). External adopters can swap or inline those references as needed.

## Layout & Invariants

- [`copier.yml`](copier.yml) — Template questions (pure static rendering; zero `_tasks`, `_jinja_extensions`, `_migrations`, or `.copier-answers.yml`).
- `template/` — Static Jinja template tree (`micro` and `standard` Python 3.14 + `uv` + `ruff` + `ty` + `pytest` + `biome` + direct-command `Taskfile.yml`).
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
