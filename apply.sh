#!/usr/bin/env bash
# apply.sh — install course-claude slide skills into a target project
#
# Usage:
#   ./apply.sh --project-dir /path/to/your/lecture-project
#   ./apply.sh --project-dir /path/to/your/lecture-project --update
#   ./apply.sh --list
#
# What this installs:
#   From claude-code-my-workflow:  CLAUDE.md scaffold, base hooks
#   From course-claude skills/:    Beamer + Quarto slide skills
#   From course-claude agents/:    Slide agents (beamer-translator, quarto-critic, etc.)
#   From ai-audit/:                /humanize + /verify-claims (for lecture note quality)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR=""
UPDATE_MODE=false
LIST_MODE=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-dir) PROJECT_DIR="$2"; shift 2 ;;
    --update)      UPDATE_MODE=true; shift ;;
    --list)        LIST_MODE=true; shift ;;
    *) echo "Unknown argument: $1"; exit 1 ;;
  esac
done

if [[ "$LIST_MODE" == true ]]; then
  echo "apply.sh would install:"
  echo ""
  echo "From course-claude skills/:"
  ls "$SCRIPT_DIR/skills/"
  echo ""
  echo "From course-claude agents/:"
  ls "$SCRIPT_DIR/agents/"
  echo ""
  echo "From ai-audit (optional prose audit):"
  echo "  skills/humanize/, skills/verify-claims/"
  echo "  agents/humanize-auditor.md, agents/claim-verifier.md"
  exit 0
fi

if [[ -z "$PROJECT_DIR" ]]; then
  echo "Error: --project-dir is required"
  exit 1
fi

if [[ ! -d "$PROJECT_DIR" ]]; then
  echo "Error: project directory not found: $PROJECT_DIR"
  exit 1
fi

echo "→ Installing course-claude into: $PROJECT_DIR"

if [[ "$UPDATE_MODE" == true ]]; then
  echo "→ Updating submodules..."
  git -C "$SCRIPT_DIR" submodule update --remote
fi

mkdir -p "$PROJECT_DIR/.claude/agents" \
         "$PROJECT_DIR/.claude/skills" \
         "$PROJECT_DIR/.claude/rules"

# ── 1. Slide skills ───────────────────────────────────────────────────────────
echo "→ Installing slide skills..."
cp -r "$SCRIPT_DIR/skills/"* "$PROJECT_DIR/.claude/skills/" 2>/dev/null || true

# ── 2. Slide agents ───────────────────────────────────────────────────────────
echo "→ Installing slide agents..."
cp "$SCRIPT_DIR/agents/"*.md "$PROJECT_DIR/.claude/agents/" 2>/dev/null || true

# ── 3. ai-audit (humanize + verify-claims) ───────────────────────────────────
AI="$SCRIPT_DIR/submodules/ai-audit"
if [[ -d "$AI/skills" ]]; then
  echo "→ Installing ai-audit skills..."
  cp -r "$AI/skills/"* "$PROJECT_DIR/.claude/skills/" 2>/dev/null || true
  cp "$AI/agents/"*.md "$PROJECT_DIR/.claude/agents/" 2>/dev/null || true
  cp "$AI/rules/"*.md "$PROJECT_DIR/.claude/rules/" 2>/dev/null || true
fi

# ── 4. Canvas content skills (built-in — no grading tools) ───────────────────
echo "→ Installing Canvas content skills..."
for skill in canvas-announce canvas-sync; do
  if [[ -d "$SCRIPT_DIR/skills/$skill" ]]; then
    cp -r "$SCRIPT_DIR/skills/$skill" "$PROJECT_DIR/.claude/skills/"
  fi
done

# ── 5. MCP config (content tools only, no CANVAS_PRIVATE) ─────────────────��──
MCP_FILE="$PROJECT_DIR/.mcp.json"
if [[ ! -f "$MCP_FILE" ]]; then
  cat > "$MCP_FILE" <<'EOF'
{
  "mcpServers": {
    "canvasmcp": {
      "type": "stdio",
      "command": "/Users/andrew.mueller/y/envs/canvasmcp/bin/canvasmcp",
      "args": [],
      "env": {
        "CANVAS_URL": "https://canvas.du.edu",
        "CANVAS_API_KEY": "<YOUR-CANVAS-TOKEN>"
      }
    }
  }
}
EOF
  chmod 600 "$MCP_FILE"
  echo "→ .mcp.json created (content tools only, no student data)"
  echo "  ⚠  Add your Canvas API token to $MCP_FILE"
else
  echo "→ .mcp.json already exists — not overwritten"
fi

GITIGNORE="$PROJECT_DIR/.gitignore"
if [[ ! -f "$GITIGNORE" ]] || ! grep -qx '.mcp.json' "$GITIGNORE"; then
  echo '.mcp.json' >> "$GITIGNORE"
fi

echo ""
echo "✓ Done. course-claude installed into $PROJECT_DIR/.claude/"
echo ""
echo "Next steps:"
echo "  1. Copy the CLAUDE.md template into your project:"
echo "     cp submodules/claude-code-my-workflow/CLAUDE.md $PROJECT_DIR/CLAUDE.md"
echo "  2. Edit CLAUDE.md: fill in [YOUR PROJECT NAME], [YOUR INSTITUTION], lecture list"
echo "  3. Add your Canvas API token to $MCP_FILE"
echo "  4. Restart Claude Code"
echo ""
echo "  Grading automation (private): https://github.com/EconGeo/burns-course"
