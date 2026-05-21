#!/usr/bin/env bash
# uninstall.sh — remove the product-docs-system skills + hook from Claude Code.
# Leaves any docs/ generated inside your projects untouched.

set -euo pipefail

CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SETTINGS="$CLAUDE_DIR/settings.json"

for skill in product-discovery feature-to-prd; do
  link="$CLAUDE_DIR/skills/$skill"
  [ -L "$link" ] && rm "$link" && echo "removed skill: $link"
done

hook="$CLAUDE_DIR/hooks/inject-product-memory.sh"
[ -L "$hook" ] || [ -f "$hook" ] && rm -f "$hook" && echo "removed hook: $hook"

if [ -f "$SETTINGS" ]; then
  python3 - "$SETTINGS" <<'PYEOF'
import json, sys
p = sys.argv[1]
with open(p) as f:
    data = json.load(f)
ss = data.get("hooks", {}).get("SessionStart", [])
for group in ss:
    group["hooks"] = [
        h for h in group.get("hooks", [])
        if "inject-product-memory.sh" not in h.get("command", "")
    ]
data.get("hooks", {})["SessionStart"] = [g for g in ss if g.get("hooks")]
if not data.get("hooks", {}).get("SessionStart"):
    data.get("hooks", {}).pop("SessionStart", None)
if data.get("hooks") == {}:
    data.pop("hooks", None)
with open(p, "w") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
print("unregistered hook from settings.json")
PYEOF
fi

echo "Done."
