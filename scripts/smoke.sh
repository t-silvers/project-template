#!/usr/bin/env bash
# Render a project-template profile into a disposable directory and verify all generated checks.

set -euo pipefail

profile="${1:-}"
case "$profile" in
  micro)
    project_name="Bus Arrival"
    include_apm="false"
    ;;
  standard)
    project_name="Smoke Standard"
    include_apm="true"
    ;;
  *)
    echo "Usage: $0 <micro|standard>" >&2
    exit 2
    ;;
esac

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
jactionlint_bin=$(mise -C "$repo_root" which jactionlint)
zizmor_bin=$(mise -C "$repo_root" which zizmor)

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

dest="$tmp/$profile"
mise -C "$repo_root" exec -- copier copy --defaults --vcs-ref=HEAD \
  -d project_name="$project_name" \
  -d profile="$profile" \
  -d include_apm="$include_apm" \
  "$repo_root" "$dest"

test ! -e "$dest/.copier-answers.yml"
if [ "$profile" = "micro" ]; then
  test ! -e "$dest/openspec"
  test ! -e "$dest/ARCHITECTURE.md"
  test ! -e "$dest/docs"
  test ! -e "$dest/renovate.json"
  test ! -e "$dest/apm.yml"
fi

git init -q "$dest"

(
  cd -- "$dest"
  export MISE_STATE_DIR="$tmp/mise-state"
  export MISE_TRUSTED_CONFIG_PATHS="$tmp"

  mise exec -- uv lock
  mise exec -- uv sync --locked

  if [ "$include_apm" = "true" ]; then
    mise exec -- apm install --no-frozen
    mise exec -- task apm:check
    # Regression guard: verify Ruff/ty/Biome ignore deployed .agents/ skill Markdown & scripts
    mkdir -p .agents/skills/_smoke_probe/scripts
    printf '```python\nx=1+2\n```\n' > .agents/skills/_smoke_probe/SKILL.md
    printf 'import nonexistent_upstream_skill_dep\n' > .agents/skills/_smoke_probe/scripts/probe.py
  fi

  if [ "$profile" = "standard" ]; then
    mise exec -- openspec lifecycle actions --json >/dev/null
  fi

  mise exec -- task check
  rm -rf .agents/skills/_smoke_probe
  if [ "$include_apm" = "true" ]; then
    mise exec -- task apm:check
  fi
  "$jactionlint_bin"
  "$zizmor_bin" --offline .
)
