#!/usr/bin/env sh
# Token Buddy v2 1-line native plugin installer for macOS & Linux
# Usage: curl -fsSL https://raw.githubusercontent.com/Ugochi56/Token-Buddy/main/install.sh | sh

set -eu

REPO_RAW="https://raw.githubusercontent.com/Ugochi56/Token-Buddy/main"

# Auto-detect .gemini root
GEMINI_ROOT=""
for cand in "${GEMINI_HOME:-}" "${ANTIGRAVITY_HOME:-}" "$HOME/.gemini" "${XDG_CONFIG_HOME:-$HOME/.config}/gemini"; do
  [ -n "$cand" ] || continue
  if [ -d "$cand/config" ] || [ -d "$cand/antigravity" ]; then
    GEMINI_ROOT="$cand"
    break
  fi
done
[ -n "$GEMINI_ROOT" ] || GEMINI_ROOT="$HOME/.gemini"

CONFIG_DIR="$GEMINI_ROOT/config"

# Clean up legacy v1 loose skills & GEMINI.md block to prevent duplicates
rm -rf "$CONFIG_DIR/skills/token-buddy" "$CONFIG_DIR/skills/token-budget"
GEMINI_MD="$CONFIG_DIR/GEMINI.md"
if [ -f "$GEMINI_MD" ]; then
  python3 - "$GEMINI_MD" <<'PYEOF'
import re, sys
from pathlib import Path
p = Path(sys.argv[1])
txt = p.read_text(encoding="utf-8")
pat = re.compile(r"\n?<!-- TOKEN-BUDDY:START -->.*?<!-- TOKEN-BUDDY:END -->\n?", re.DOTALL)
if pat.search(txt):
    cleaned = pat.sub("\n", txt).strip()
    if cleaned:
        p.write_text(cleaned + "\n", encoding="utf-8")
    else:
        p.unlink()
PYEOF
fi

# Install native Antigravity plugin bundle
PLUGIN_DEST="$CONFIG_DIR/plugins/token-buddy"
SKILL_DEST="$PLUGIN_DEST/skills/token-buddy"
mkdir -p "$PLUGIN_DEST/rules" "$PLUGIN_DEST/assets" "$SKILL_DEST/scripts" "$SKILL_DEST/references"

echo "Installing Token Buddy v2 plugin into $PLUGIN_DEST ..."
curl -fsSL "$REPO_RAW/plugin.json" -o "$PLUGIN_DEST/plugin.json"
curl -fsSL "$REPO_RAW/README.md" -o "$PLUGIN_DEST/README.md"
curl -fsSL "$REPO_RAW/rules/AGENTS.md" -o "$PLUGIN_DEST/rules/AGENTS.md"
curl -fsSL "$REPO_RAW/assets/token-buddy-banner.webp" -o "$PLUGIN_DEST/assets/token-buddy-banner.webp"
curl -fsSL "$REPO_RAW/.agents/skills/token-buddy/SKILL.md" -o "$SKILL_DEST/SKILL.md"
curl -fsSL "$REPO_RAW/.agents/skills/token-buddy/references/complexity-rubric.md" -o "$SKILL_DEST/references/complexity-rubric.md"
curl -fsSL "$REPO_RAW/.agents/skills/token-buddy/scripts/locate_gemini.py" -o "$SKILL_DEST/scripts/locate_gemini.py"
curl -fsSL "$REPO_RAW/.agents/skills/token-buddy/scripts/dashboard.py" -o "$SKILL_DEST/scripts/dashboard.py"

# Create `token-buddy` CLI launcher
BIN_DIR="$HOME/.local/bin"
mkdir -p "$BIN_DIR"
DASHBOARD="$SKILL_DEST/scripts/dashboard.py"
SHIM="$BIN_DIR/token-buddy"
cat > "$SHIM" <<EOF
#!/usr/bin/env sh
exec python3 "$DASHBOARD" "\$@"
EOF
chmod +x "$SHIM"

echo ""
echo "Token Buddy v2 installed as a native Antigravity plugin!"
echo "  Plugin   : $PLUGIN_DEST"
echo "  Manage   : /plugin -> Token Buddy (enable/disable in 1 click)"
echo "  Launcher : $SHIM"
case ":${PATH:-}:" in
  *":$BIN_DIR:"*) echo "  Live CLI : token-buddy --watch 5" ;;
  *) echo "  Note     : Add $BIN_DIR to PATH, or run: python3 \"$DASHBOARD\"" ;;
esac

# Auto-run the dashboard immediately
python3 "$DASHBOARD"
