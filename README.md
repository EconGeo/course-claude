RETIRED 2026-09-10. `~/Courses/.claude/skills/` is the source of truth for every
course skill; upstream updates from `claude-code-my-workflow` and `ai-audit` are
deliberately severed because the fleet's copies have diverged and are edited in
place. Do not run `apply.sh` (deleted); it overwrote the edited skills.

### Removed 2026-09-03 — do not reintroduce

NOT installed -- deleted 2026-09-03 as dead against this pipeline:
  translate-to-quarto, compile-latex, deploy, extract-tikz, new-diagram,
  create-lecture, qa-quarto; agents beamer-translator, quarto-critic, quarto-fixer.
  Also validate-bib (no .bib exists anywhere in the fleet).
  All operated on a Slides/*.tex source, an HTML/GitHub-Pages output, or a
  bibliography this fleet does not have. Zero .tex decks, zero tikzpicture
  blocks; .qmd renders straight to PDF.
