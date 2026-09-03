# course-claude: AI-Powered Lecture Development

Claude Code skills for developing academic course slides. **One pipeline: Quarto `.qmd`
with `format: beamer`, rendered straight to PDF.** Multi-agent quality review over that
output. No RevealJS, no HTML, no GitHub Pages, no `.tex` source, no PowerPoint.

---

## What you get

| Component | Source | What it provides |
|-----------|--------|-----------------|
| Slide skills | course-claude (first-party, adapted) | `/slide-builder`, `/slide-excellence`, `/visual-audit`, `/pedagogy-review`, `/proofread` |
| Canvas skills | course-claude (first-party) | `/canvas-announce`, `/canvas-sync` |
| Slide agents | course-claude (first-party) | slide-auditor |
| Review agents | [claude-code-my-workflow](https://github.com/EconGeo/claude-code-my-workflow) | pedagogy-reviewer, proofreader, tikz-reviewer, domain-reviewer, verifier |
| Rules | course-claude (first-party, adapted) | content invariants, quality gates, the TikZ set, overlay ban, verification and proofreading protocols |
| Workflow skills | claude-code-my-workflow | `/checkpoint`, `/commit`, `/learn`, `/promote-memory`, `/prompt`, `/validate-bib`, and siblings |
| Prose audit | [ai-audit](https://github.com/EconGeo/ai-audit) | `/humanize`, `/verify-claims` |

### Removed 2026-09-03 — do not reintroduce

`/translate-to-quarto`, `/compile-latex`, `/deploy`, `/extract-tikz`, `/new-diagram`,
`/create-lecture`, `/qa-quarto`, and the agents beamer-translator, quarto-critic and
quarto-fixer.

Every one of them operated on a `Slides/*.tex` source or an HTML/GitHub-Pages output.
This pipeline has **zero `.tex` decks and zero `tikzpicture` blocks**, and renders `.qmd`
directly to PDF, so they could not fire — but they were still being dispatched, and the
live skills had grown defensive prose to route around them.

**The first-party skills, agents and rules are ADAPTED to this pipeline and `apply.sh`
never copies them from the upstream submodule.** Upstream's versions recommend CSS fixes,
demand SVG instead of PDF figures, and offer tabsets and speaker notes as overflow
remedies — all correct for RevealJS, all wrong here.

---

## Prerequisites

**Required:**
- Claude Code (free or paid plan)
- Quarto CLI: download from [quarto.org](https://quarto.org/docs/get-started/)
- A LaTeX install providing `lualatex` (e.g. `brew install --cask mactex-no-gui`)

**Optional:**
- R + `knitr` (if slides include R output)

---

## Install

```bash
git clone --recurse-submodules https://github.com/EconGeo/course-claude.git
cd course-claude

# Install into your project
./apply.sh --project-dir ~/path/to/your-lecture-project

# Copy and configure the CLAUDE.md template
cp submodules/claude-code-my-workflow/CLAUDE.md ~/path/to/your-lecture-project/CLAUDE.md
# Edit CLAUDE.md: fill in [YOUR PROJECT NAME], [YOUR INSTITUTION], lecture list
```

### Project folder structure

After installing, your project should look like:

```
your-course/
├── CLAUDE.md                    # Your course config
├── .claude/                     # Installed by apply.sh (skills, agents, rules)
├── slides/                      # Quarto .qmd decks, format: beamer
│   └── _theme -> slide_pipeline/_theme   # symlink to the shared DU theme
├── activities/                  # worksheets and in-class material (markdown)
├── assignments/                 # instruction sheets + rubrics
├── data/                        # sourced datasets, each with a SOURCES.md
└── canvas/                      # Canvas sync package
```

See `submodules/claude-code-my-workflow/` for the template structure.

---

## Key skills

| Skill | What it does |
|-------|-------------|
| `/compile-latex [file]` | 3-pass XeLaTeX + bibtex |
| `/translate-to-quarto [file]` | Beamer → Quarto RevealJS translation |
| `/qa-quarto [LectureN]` | Adversarial Quarto vs Beamer parity QA |
| `/visual-audit [file]` | Slide layout audit (overflow, fonts, spacing) |
| `/pedagogy-review [file]` | Narrative, notation, and pacing review |
| `/proofread [file]` | Grammar/typos/overflow review |
| `/slide-excellence [file]` | Combined multi-agent review |
| `/extract-tikz [LectureN]` | TikZ → PDF → SVG extraction |
| `/deploy [LectureN]` | Render Quarto + sync to docs/ for GitHub Pages |
| `/humanize [file]` | Detect AI-voice tells in lecture notes |

---

## Workflow

### Beamer-first (recommended)

1. Write slides in Beamer (`.tex`)
2. `/compile-latex` to verify PDF compiles
3. `/translate-to-quarto` to generate the RevealJS version
4. `/qa-quarto` to verify parity
5. `/deploy` to publish to GitHub Pages

### Quality gates

| Score | Meaning |
|-------|---------|
| 80 | Good enough to commit |
| 90 | Ready for deployment |
| 95 | Aspirational |

---

## GitHub Pages deployment

The `/deploy` skill runs `scripts/sync_to_docs.sh` which:
1. Renders Quarto to `docs/`
2. Commits the docs/ changes
3. GitHub Pages serves from `docs/`

Enable GitHub Pages: repo Settings → Pages → Source: `docs/` folder on `main`.

---

## Uninstall

```bash
rm -rf /your-project/.claude/
```

No Python environments, no global state. Just `.claude/` files.
