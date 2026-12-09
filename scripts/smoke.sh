#!/usr/bin/env bash
# Render a project-template target into a disposable directory and verify all generated checks.

set -euo pipefail

target="${1:-}"
case "$target" in
  micro)
    template="python"
    profile="micro"
    project_name="Bus Arrival"
    ;;
  standard)
    template="python"
    profile="standard"
    project_name="Smoke Standard"
    ;;
  dlt)
    template="dlt"
    profile=""
    project_name="Smoke DLT"
    ;;
  *)
    echo "Usage: $0 <micro|standard|dlt>" >&2
    exit 2
    ;;
esac

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
jactionlint_bin=$(mise -C "$repo_root" which jactionlint)
zizmor_bin=$(mise -C "$repo_root" which zizmor)

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

dest="$tmp/$target"
copier_args=(
  --defaults
  --vcs-ref=HEAD
  -d template="$template"
  -d project_name="$project_name"
)
if [ -n "$profile" ]; then
  copier_args+=(-d profile="$profile")
fi

mise -C "$repo_root" exec -- copier copy "${copier_args[@]}" "$repo_root" "$dest"

test ! -e "$dest/.copier-answers.yml"
test ! -e "$dest/AGENTS.md"
test ! -e "$dest/openspec"
test ! -e "$dest/apm.yml"
test ! -e "$dest/biome.json"
test ! -e "$dest/docs"

case "$target" in
  micro)
    test ! -e "$dest/ARCHITECTURE.md"
    test ! -e "$dest/renovate.json"
    test ! -e "$dest/.github"
    test ! -e "$dest/.gitattributes"
    ;;
  standard)
    test -f "$dest/ARCHITECTURE.md"
    test -f "$dest/renovate.json"
    test -f "$dest/.github/workflows/ci.yml"
    test ! -e "$dest/.github/jactionlint.yaml"
    test -f "$dest/.gitattributes"
    ;;
  dlt)
    test ! -e "$dest/__init__.py"
    test ! -e "$dest/.dlt/secrets.toml"
    test -f "$dest/.dlt/config.toml"
    test -f "$dest/.dlt/secrets.toml.example"
    test -f "$dest/mise.dev.toml"
    test -f "$dest/pipeline.py"
    test -f "$dest/sources/__init__.py"
    ;;
esac

git init -q "$dest"

(
  cd -- "$dest"
  export MISE_STATE_DIR="$tmp/mise-state"
  export MISE_TRUSTED_CONFIG_PATHS="$tmp"

  mise exec -- uv lock
  mise exec -- uv sync --locked
  mise exec -- task check
  if [ "$target" = "dlt" ]; then
    mise -E dev exec -- python -c '
import os
assert os.environ["DLT_DATA_DIR"].endswith("/data/scratch"), os.environ["DLT_DATA_DIR"]
assert os.environ["DLT_LOCAL_DIR"].endswith("/data/scratch"), os.environ["DLT_LOCAL_DIR"]
assert os.environ["PIPELINES__SMOKE_DLT__REFRESH"] == "drop_sources"
'
  fi
  if [ "$target" = "standard" ]; then
    "$jactionlint_bin"
    "$zizmor_bin" --offline .
  fi
)
