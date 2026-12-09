#!/usr/bin/env bash
# Render a project-template profile into a disposable directory and verify all generated checks.

set -euo pipefail

profile="${1:-}"
case "$profile" in
  micro)
    project_name="Bus Arrival"
    ;;
  standard)
    project_name="Smoke Standard"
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
  "$repo_root" "$dest"

test ! -e "$dest/.copier-answers.yml"
test ! -e "$dest/AGENTS.md"
test ! -e "$dest/openspec"
test ! -e "$dest/apm.yml"
test ! -e "$dest/biome.json"
test ! -e "$dest/docs"
if [ "$profile" = "micro" ]; then
  test ! -e "$dest/ARCHITECTURE.md"
  test ! -e "$dest/renovate.json"
  test ! -e "$dest/.github"
  test ! -e "$dest/.gitattributes"
else
  test -f "$dest/ARCHITECTURE.md"
  test -f "$dest/renovate.json"
  test -f "$dest/.github/workflows/ci.yml"
  test ! -e "$dest/.github/jactionlint.yaml"
  test -f "$dest/.gitattributes"
fi

git init -q "$dest"

(
  cd -- "$dest"
  export MISE_STATE_DIR="$tmp/mise-state"
  export MISE_TRUSTED_CONFIG_PATHS="$tmp"

  mise exec -- uv lock
  mise exec -- uv sync --locked
  mise exec -- task check
  if [ "$profile" = "standard" ]; then
    "$jactionlint_bin"
    "$zizmor_bin" --offline .
  fi
)
