#!/usr/bin/env bash
# apply.sh — install course-claude slide skills into a target course project
#
# Usage:
#   ./apply.sh --project-dir /path/to/your/course                        # first install
#   ./apply.sh --project-dir /path/to/your/course --update               # pull latest + reinstall
#   ./apply.sh --project-dir /path/to/your/course --with-zotpilot        # include ZotPilot skills
#   ./apply.sh --list  # show what would be installed
#
# What this installs (slide-focused subset of pedrohcgs/claude-code-my-workflow):
#   Skills:  compile-latex, pedagogy-review, proofread, qa-quarto, slide-excellence,
#            translate-to-quarto, visual-audit, extract-tikz, deploy, commit,
#            context-status, create-lecture, new-diagram, checkpoint, compress-session,
#            promote-memory, permission-check, prompt, prompt-only, validate-bib,
#            humanize, verify-claims
#   Agents:  beamer-translator, pedagogy-reviewer, proofreader, quarto-critic,
#            quarto-fixer, slide-auditor, tikz-reviewer, domain-reviewer, verifier,
#            humanize-auditor, claim-verifier, promote-memory-council
#   Rules:   From ai-audit: ai-disclosure.md
#
# With --with-zotpilot (optional):
#   Skills:  seed-papers, ztp-profile, ztp-research, ztp-review, ztp-setup, ztp-tutor
#
# What this does NOT install (research pipeline — use research-claude for these):
#   Skills:  strategize, write, coder, data-analysis, review-paper, literature search
#   Agents:  coder, writer, strategist, theorist, editor, domain/methods referees

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR=""
UPDATE_MODE=false
LIST_MODE=false
WITH_ZOTPILOT=false

# Parse arguments
while [[ $# -gt 0 ]]; do
  case "$1" in
    --project-dir)   PROJECT_DIR="$2"; shift 2 ;;
    --update)        UPDATE_MODE=true; shift ;;
    --list)          LIST_MODE=true; shift ;;
    --with-zotpilot) WITH_ZOTPILOT=true; shift ;;
    *) echo "Unknown argument: $1"; exit 1 ;;
  esac
done

# Slide skills to install from pedrohcgs submodule
SLIDE_SKILLS=(
  compile-latex
  pedagogy-review
  proofread
  qa-quarto
  slide-excellence
  translate-to-quarto
  visual-audit
  extract-tikz
  deploy
  commit
  context-status
  create-lecture
  new-diagram
  checkpoint
  compress-session
  promote-memory
  permission-check
  prompt
  prompt-only
  validate-bib
  humanize
  verify-claims
  learn
)

# ZotPilot skills to install (optional, requires --with-zotpilot)
ZTP_SKILLS=(
  seed-papers
  ztp-profile
  ztp-research
  ztp-review
  ztp-setup
  ztp-tutor
)

# Slide agents to install from pedrohcgs submodule
SLIDE_AGENTS=(
  beamer-translator.md
  pedagogy-reviewer.md
  proofreader.md
  quarto-critic.md
  quarto-fixer.md
  slide-auditor.md
  tikz-reviewer.md
  domain-reviewer.md
  verifier.md
  humanize-auditor.md
  claim-verifier.md
  promote-memory-council.md
)

if [[ "$LIST_MODE" == true ]]; then
  echo "apply.sh would install:"
  echo ""
  echo "From pedrohcgs/claude-code-my-workflow (submodules/claude-code-my-workflow):"
  echo "  Skills (slide-focused):"
  for s in "${SLIDE_SKILLS[@]}"; do echo "    .claude/skills/$s/"; done
  echo ""
  echo "  Agents (slide-focused):"
  for a in "${SLIDE_AGENTS[@]}"; do echo "    .claude/agents/$a"; done
  echo ""
  echo "From ai-audit (submodules/ai-audit):"
  echo "  .claude/rules/ai-disclosure.md"
  echo ""
  echo "Optional (add --with-zotpilot to include):"
  echo "From ZotPilot (submodules/ZotPilot):"
  for s in "${ZTP_SKILLS[@]}"; do echo "    .claude/skills/$s/"; done
  echo ""
  echo "NOT installed (research pipeline — use research-claude for these):"
  echo "  strategize, write, coder, review-paper, data-analysis, lit-review,"
  echo "  editor, methods-referee, domain-referee, coder, writer, ..."
  exit 0
fi

if [[ -z "$PROJECT_DIR" ]]; then
  echo "Error: --project-dir is required"
  echo "Usage: ./apply.sh --project-dir /path/to/your/course"
  exit 1
fi

if [[ ! -d "$PROJECT_DIR" ]]; then
  echo "Error: project directory not found: $PROJECT_DIR"
  exit 1
fi

echo "→ Installing course-claude into: $PROJECT_DIR"
echo ""

# Update submodules if requested
if [[ "$UPDATE_MODE" == true ]]; then
  echo "→ Updating submodules..."
  git -C "$SCRIPT_DIR" submodule update --remote
fi

# Create .claude/ subdirectories
mkdir -p "$PROJECT_DIR/.claude/agents" \
         "$PROJECT_DIR/.claude/skills" \
         "$PROJECT_DIR/.claude/rules"

# ── 1. pedrohcgs: selected slide skills ──────────────────────────────────────
BASE="$SCRIPT_DIR/submodules/claude-code-my-workflow"
if [[ -d "$BASE/.claude/skills" ]]; then
  echo "→ Installing slide skills from pedrohcgs/claude-code-my-workflow..."
  for skill in "${SLIDE_SKILLS[@]}"; do
    if [[ -d "$BASE/.claude/skills/$skill" ]]; then
      cp -r "$BASE/.claude/skills/$skill" "$PROJECT_DIR/.claude/skills/"
    fi
  done
fi

# ── 2. pedrohcgs: selected slide agents ──────────────────────────────────────
if [[ -d "$BASE/.claude/agents" ]]; then
  echo "→ Installing slide agents from pedrohcgs/claude-code-my-workflow..."
  for agent in "${SLIDE_AGENTS[@]}"; do
    if [[ -f "$BASE/.claude/agents/$agent" ]]; then
      cp "$BASE/.claude/agents/$agent" "$PROJECT_DIR/.claude/agents/"
    fi
  done
fi

# ── 3. ai-audit: ai-disclosure rule ──────────────────────────────────────────
AI="$SCRIPT_DIR/submodules/ai-audit"
if [[ -f "$AI/rules/ai-disclosure.md" ]]; then
  echo "→ Installing ai-disclosure rule from ai-audit..."
  cp "$AI/rules/ai-disclosure.md" "$PROJECT_DIR/.claude/rules/"
fi

# ── 4. ZotPilot: Zotero research skills (optional) ───────────────────────────
if [[ "$WITH_ZOTPILOT" == true ]]; then
  ZTP="$SCRIPT_DIR/submodules/ZotPilot/claude-skills"
  if [[ -d "$ZTP" ]]; then
    echo "→ Installing ZotPilot skills..."
    for skill in "${ZTP_SKILLS[@]}"; do
      if [[ -d "$ZTP/$skill" ]]; then
        cp -r "$ZTP/$skill" "$PROJECT_DIR/.claude/skills/"
      fi
    done
  fi
fi

echo ""
echo "✓ Done. course-claude installed into $PROJECT_DIR/.claude/"
echo ""
echo "Next steps:"
echo "  1. Ensure XeLaTeX is installed: brew install --cask mactex-no-gui"
echo "  2. Ensure Quarto CLI is installed: https://quarto.org/docs/get-started/"
echo "  3. Restart Claude Code"
echo "  4. Start a new lecture: /create-lecture"
if [[ "$WITH_ZOTPILOT" == true ]]; then
  echo "  5. (ZotPilot) Run: pip install zotpilot && zotpilot setup"
  echo "     Then add the ZotPilot MCP server to .claude/settings.json"
fi
