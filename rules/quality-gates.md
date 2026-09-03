---
paths:
  - "*-course/slides/**/*.qmd"
  - "*-course/activities/**/*.md"
  - "*-course/assignments/**/*.md"
  - "*-course/**/R/**/*.R"
  - "*-course/**/scripts/**/*.R"
---

# Quality Review & Scoring Rubrics

> **Framing — this is advisory, and nothing enforces it automatically.** The upstream template ran
> a `quality_score.py` from inside its `/commit` skill; **that script does not exist in this
> fleet** and no hook or pre-commit blocks anything. "Gate" here means "a threshold a reviewing
> agent reports against," not "a repo-wide block." The rubric's job is to make review findings
> comparable, not to stop a commit.

## Thresholds

- **80/100 = Commit** — good enough to save
- **90/100 = Publish** — ready to render for Canvas or hand to students
- **95/100 = Excellence** — aspirational

## Slide decks (Quarto `.qmd` → Beamer PDF)

| Severity | Issue | Deduction |
|----------|-------|-----------|
| Critical | Render failure (`quarto render --to beamer` errors) | -100 |
| Critical | Fabricated data presented as a real-world fact | -100 |
| Critical | Content exceeds slide boundary / equation overflow | -20 |
| Critical | Real-data exhibit missing source or as-of date (INV-5) | -15 |
| Critical | Broken citation or dead link | -15 |
| Critical | Typo in an equation | -10 |
| Critical | Overfull hbox > 10pt | -10 |
| Major | Text overflow | -5 |
| Major | TikZ label overlap | -5 |
| Major | Raw HTML in a `.qmd` (INV-2) | -5 |
| Major | Notation inconsistency across the deck | -3 |
| Major | More than 2 callouts on a slide (INV-7) | -3 |
| Minor | Font size reduction to make content fit | -1 per slide |
| Minor | Long lines (>100 chars) | -1 (EXCEPT documented math formulas) |

## Handouts and assignment sheets (`.md` → PDF)

| Severity | Issue | Deduction |
|----------|-------|-----------|
| Critical | Render failure through `handout_pipeline` / `build_course.py` | -100 |
| Critical | A term date, weekday, or term name in generic content (INV-9) | -20 |
| Critical | `$____` or other blank-fill syntax that breaks LaTeX math mode | -20 |
| Major | Rubric that sums to 100 only if every planned item ships | -10 |
| Major | Missing rubric table on a graded assignment | -5 |

## R / Python scripts

| Severity | Issue | Deduction |
|----------|-------|-----------|
| Critical | Syntax errors | -100 |
| Critical | Top-level assignment masking a package or builtin name (INV-12) | -30 |
| Critical | Domain-specific bugs | -30 |
| Critical | Hardcoded absolute path or inlined secret (INV-11) | -20 |
| Major | Missing `set.seed()` (INV-10) | -10 |
| Major | Network call at render time instead of reading the dated cache (INV-4) | -10 |
| Major | Missing figure generation | -5 |

## Who applies this

- `/slide-excellence`, `/visual-audit`, `/pedagogy-review`, `/proofread` — report findings against
  these rows so scores are comparable across passes.
- `tikz-reviewer`, `slide-auditor`, `proofreader` — cite the row and the deduction.
- A score below 80 is worth surfacing to Drew before the deck goes to Canvas. Below 90, list the
  recommendations and let him decide.

## Quality reports

Write review reports to the session scratchpad by default. If a report should be kept, put it in
`<course>/quality_reports/YYYY-MM-DD_<deck-or-topic>.md` — that directory is a build/review
artifact and is gitignored like any other.
