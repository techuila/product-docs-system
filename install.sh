#!/usr/bin/env bash
# install.sh — install the product-docs-system skills + hook for Claude Code.
#
# Symlinks the two skills into ~/.claude/skills/, symlinks the SessionStart
# hook into ~/.claude/hooks/, and registers the hook in ~/.claude/settings.json
# (idempotent — safe to re-run; updates flow in with `git pull`).

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SKILLS_DIR="$CLAUDE_DIR/skills"
HOOKS_DIR="$CLAUDE_DIR/hooks"
SETTINGS="$CLAUDE_DIR/settings.json"
HOOK_SRC="$REPO_DIR/hooks/inject-product-memory.sh"
HOOK_DEST="$HOOKS_DIR/inject-product-memory.sh"

echo "Installing product-docs-system from: $REPO_DIR"
mkdir -p "$SKILLS_DIR" "$HOOKS_DIR"

# --- Skills -----------------------------------------------------------------
for skill in product-discovery feature-to-prd; do
  ln -sfn "$REPO_DIR/skills/$skill" "$SKILLS_DIR/$skill"
  echo "  skill   -> $SKILLS_DIR/$skill"
done
chmod +x "$REPO_DIR/skills/product-discovery/scripts/check-domain.sh" 2>/dev/null || true

# --- Hook script ------------------------------------------------------------
chmod +x "$HOOK_SRC" 2>/dev/null || true
ln -sfn "$HOOK_SRC" "$HOOK_DEST"
echo "  hook    -> $HOOK_DEST"

# --- Register the SessionStart hook in settings.json ------------------------
[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"

python3 - "$SETTINGS" "$HOOK_DEST" <<'PYEOF'
import json, sys

settings_path, hook_cmd_path = sys.argv[1], sys.argv[2]
command = f"bash {hook_cmd_path}"

with open(settings_path) as f:
    try:
        data = json.load(f)
    except json.JSONDecodeError:
        print("  ! settings.json is not valid JSON — register the hook manually.")
        sys.exit(1)

hooks = data.setdefault("hooks", {})
session_start = hooks.setdefault("SessionStart", [])

already = any(
    h.get("type") == "command" and "inject-product-memory.sh" in h.get("command", "")
    for group in session_start
    for h in group.get("hooks", [])
)

if already:
    print("  hook    already registered in settings.json")
else:
    session_start.append({"hooks": [{"type": "command", "command": command}]})
    with open(settings_path, "w") as f:
        json.dump(data, f, indent=2)
        f.write("\n")
    print("  hook    registered in settings.json (SessionStart)")
PYEOF

echo
echo "Done. Restart Claude Code (or start a new session) to load the skills."
echo "Skills: product-discovery, feature-to-prd"
