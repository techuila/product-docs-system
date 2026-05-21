#!/usr/bin/env bash
# inject-product-memory.sh — Claude Code SessionStart hook.
#
# Purpose: give every session (and therefore every skill) shared, automatic
# awareness of the current project's product context and live status.
#
# It injects two things into the session context, when available:
#   1. docs/product-context.md  — the canonical product "memory" file written
#      by the product-discovery skill (overview, features, brand, domains).
#   2. A snapshot of open GitHub issues — the project status "database" that
#      feature-to-prd keeps up to date (feat/fix/etc. all live as issues).
#
# The hook is silent and harmless when there is no product doc / no repo /
# no gh CLI, so it is safe to enable globally at user level.

set -u

# Resolve the project directory (cwd of the session).
PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$PWD}"
cd "$PROJECT_DIR" 2>/dev/null || exit 0

CONTEXT_FILE=""
for candidate in "docs/product-context.md" "product-context.md"; do
  if [ -f "$candidate" ]; then
    CONTEXT_FILE="$candidate"
    break
  fi
done

# Nothing to inject — exit quietly.
if [ -z "$CONTEXT_FILE" ]; then
  exit 0
fi

CONTEXT=$(cat "$CONTEXT_FILE" 2>/dev/null)

# --- Live GitHub issue snapshot (project status database) -------------------
ISSUES=""
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  ISSUE_LIST=$(gh issue list --state open --limit 40 \
    --json number,title,labels \
    --jq '.[] | "  #\(.number) [\([.labels[].name] | join(","))] \(.title)"' \
    2>/dev/null)
  COUNTS=$(gh issue list --state open --limit 200 --json number --jq 'length' 2>/dev/null)
  CLOSED=$(gh issue list --state closed --limit 200 --json number --jq 'length' 2>/dev/null)
  if [ -n "$ISSUE_LIST" ]; then
    ISSUES=$(printf 'Open issues: %s | Closed (recent): %s\n%s' \
      "${COUNTS:-?}" "${CLOSED:-?}" "$ISSUE_LIST")
  fi
fi

# --- Emit additionalContext as JSON ----------------------------------------
TMP_FILE=$(mktemp "${TMPDIR:-/tmp}/product-memory.XXXXXX")
trap 'rm -f "$TMP_FILE"' EXIT

{
  echo "# Product Context (auto-loaded from ${CONTEXT_FILE})"
  echo
  echo "This project has a product documentation set under docs/. The summary"
  echo "below is the shared memory all skills should rely on. Full docs:"
  echo "docs/product-overview.md, docs/product-specification.md,"
  echo "docs/brand-guidelines.md, and PRDs under docs/prds/."
  echo
  echo "$CONTEXT"
  if [ -n "$ISSUES" ]; then
    echo
    echo "## Live Project Status — GitHub Issues (source of truth)"
    echo "Issues are the project's task database. feat/fix/chore work all"
    echo "lives here. Treat this as current project state:"
    echo
    echo "$ISSUES"
  fi
} > "$TMP_FILE"

# Build JSON safely (proper escaping) with python.
python3 - "$TMP_FILE" <<'PYEOF'
import json, sys
with open(sys.argv[1]) as f:
    text = f.read()
print(json.dumps({
    "hookSpecificOutput": {
        "hookEventName": "SessionStart",
        "additionalContext": text,
    }
}))
PYEOF
