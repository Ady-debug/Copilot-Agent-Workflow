#!/usr/bin/env bash
# Renders all *.template files by substituting variables from project.env.
# Usage: bash scripts/render-templates.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Source project config
# shellcheck source=../project.env
source "$PROJECT_ROOT/project.env"

echo "Rendering templates with:"
echo "  REPO_OWNER=$REPO_OWNER"
echo "  REPO_NAME=$REPO_NAME"
echo "  DEFAULT_BRANCH=$DEFAULT_BRANCH"
echo ""

# Find all .template files and render them
find "$PROJECT_ROOT" -name '*.template' -not -path '*/node_modules/*' | sort | while read -r template; do
  output="${template%.template}"
  rel_template="${template#"$PROJECT_ROOT"/}"
  rel_output="${output#"$PROJECT_ROOT"/}"
  echo "  $rel_template → $rel_output"
  sed \
    -e "s|{{REPO_OWNER}}|$REPO_OWNER|g" \
    -e "s|{{REPO_NAME}}|$REPO_NAME|g" \
    -e "s|{{DEFAULT_BRANCH}}|$DEFAULT_BRANCH|g" \
    "$template" > "$output"
done

# Make shell scripts executable
find "$PROJECT_ROOT" -name '*.sh' -not -name '*.template' -exec chmod +x {} \;

echo ""
echo "Done. All templates rendered."
