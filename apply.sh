#!/usr/bin/env bash
# apply.sh — install course-claude slide skills into a target project
#
# Usage:
#   ./apply.sh --project-dir /path/to/your/lecture-project    # first install
#   ./apply.sh --project-dir /path/to/your/lecture-project --update  # pull latest + reinstall
#   ./apply.sh --list  # show what would be installed
#
# What this installs:
#   From submodules/claude-code-my-workflow (upstream):
#     Skills: compile-latex, deploy, extract-tikz, new-diagram, pedagogy-review,
#             proofread, qa-quarto, slide-excellence, translate-to-quarto, visual-audit,
#             create-lecture, commit, checkpoint, humanize, verify-claims, and more
#     Agents: beamer-translator, pedagogy-reviewer, proofreader, quarto-critic,
#             quarto-fixer, slide-auditor, tikz-reviewer, and more
#   From submodules/ai-audit (upstream):
#     Rules:  ai-disclosure.md
#   From course-claude/skills/ (DU-specific, first-party only):
#     Skills: canvas-announce, canvas-sync, slide-builder
#   MCP:      .mcp.json with CanvasMCP content tools (no CANVAS_PRIVATE)
#
# Grading tools (canvas-grade, canvas-ingest, CANVAS_PRIVATE):
#   → Use burns-course (private): https://github.com/EconGeo/burns-course

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR=""
UPDATE_MODE=false
LIST_MODE=false

# Slide skills to install from upstream submodule
SLIDE_SKILLS=(
  compile-latex
  create-lecture
  deploy
  extract-tikz
  new-diagram
  pedagogy-review
  proofread
  qa-quarto
  slide-excellence
  translate-to-quarto
  visual-audit
  checkpoint
  commit
  compress-session
  context-status
  humanize
  learn
  permission-check
  promote-memory
  prompt
  prompt-only
  validate-bib
  verify-claims
)

# Slide agents to install from upstream submodule
SLIDE_AGENTS=(
  beamer-translator.md
  claim-verifier.md
  domain-reviewer.md
  humanize-auditor.md
  pedagogy-reviewer.md
  promote-memory-council.md
  proofreader.md
  quarto-critic.md
  quarto-fixer.md
  slide-auditor.md
  tikz-reviewer.md
  verifier.md
)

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
  echo "From submodules/claude-code-my-workflow (upstream):"
  echo "  Skills:"
  for s in "${SLIDE_SKILLS[@]}"; do echo "    .claude/skills/$s/"; done
  echo "  Agents:"
  for a in "${SLIDE_AGENTS[@]}"; do echo "    .claude/agents/$a"; done
  echo ""
  echo "From submodules/ai-audit (upstream):"
  echo "  .claude/rules/ai-disclosure.md"
  echo ""
  echo "From course-claude/skills/ (DU-specific, first-party):"
  echo "  .claude/skills/canvas-announce/"
  echo "  .claude/skills/canvas-sync/"
  echo "  .claude/skills/slide-builder/"
  echo "  .mcp.json (content tools only)"
  echo ""
  echo "NOT installed (grading — use burns-course):"
  echo "  canvas-grade, canvas-ingest, CANVAS_PRIVATE tools"
  exit 0
fi

if [[ -z "$PROJECT_DIR" ]]; then
  echo "Error: --project-dir is required"
  echo "Usage: ./apply.sh --project-dir /path/to/your/project"
  exit 1
fi

if [[ ! -d "$PROJECT_DIR" ]]; then
  echo "Error: project directory not found: $PROJECT_DIR"
  exit 1
fi

echo "→ Installing course-claude into: $PROJECT_DIR"
echo ""

if [[ "$UPDATE_MODE" == true ]]; then
  echo "→ Updating submodules..."
  git -C "$SCRIPT_DIR" submodule update --remote
fi

mkdir -p "$PROJECT_DIR/.claude/agents" \
         "$PROJECT_DIR/.claude/skills" \
         "$PROJECT_DIR/.claude/rules"

# ── 1. Upstream: slide skills from pedrohcgs/claude-code-my-workflow ─────────
BASE="$SCRIPT_DIR/submodules/claude-code-my-workflow"
if [[ -d "$BASE/.claude/skills" ]]; then
  echo "→ Installing slide skills from upstream submodule..."
  for skill in "${SLIDE_SKILLS[@]}"; do
    if [[ -d "$BASE/.claude/skills/$skill" ]]; then
      cp -r "$BASE/.claude/skills/$skill" "$PROJECT_DIR/.claude/skills/"
    fi
  done
else
  echo "⚠  Submodule not populated. Run: git submodule update --init"
fi

# ── 2. Upstream: slide agents from pedrohcgs/claude-code-my-workflow ─────────
if [[ -d "$BASE/.claude/agents" ]]; then
  echo "→ Installing slide agents from upstream submodule..."
  for agent in "${SLIDE_AGENTS[@]}"; do
    if [[ -f "$BASE/.claude/agents/$agent" ]]; then
      cp "$BASE/.claude/agents/$agent" "$PROJECT_DIR/.claude/agents/"
    fi
  done
fi

# ── 3. Upstream: ai-disclosure rule from ai-audit ────────────────────────────
AI="$SCRIPT_DIR/submodules/ai-audit"
if [[ -f "$AI/rules/ai-disclosure.md" ]]; then
  echo "→ Installing ai-disclosure rule from ai-audit submodule..."
  cp "$AI/rules/ai-disclosure.md" "$PROJECT_DIR/.claude/rules/"
fi

# ── 4. First-party: DU-specific Canvas content skills ────────────────────────
# These live in course-claude/skills/ because they are institution-specific.
# Grading tools (canvas-grade, canvas-ingest) are in burns-course (private).
echo "→ Installing DU-specific Canvas content skills..."
for skill in canvas-announce canvas-sync slide-builder; do
  if [[ -d "$SCRIPT_DIR/skills/$skill" ]]; then
    cp -r "$SCRIPT_DIR/skills/$skill" "$PROJECT_DIR/.claude/skills/"
  fi
done

# ── 5. MCP config (content tools only — no CANVAS_PRIVATE) ───────────────────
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
echo "     cp $SCRIPT_DIR/submodules/claude-code-my-workflow/CLAUDE.md $PROJECT_DIR/CLAUDE.md"
echo "  2. Edit CLAUDE.md: fill in [YOUR PROJECT NAME], [YOUR INSTITUTION], lecture list"
echo "  3. Add your Canvas API token to $MCP_FILE"
echo "  4. Restart Claude Code"
echo ""
echo "  Grading automation (private): https://github.com/EconGeo/burns-course"
