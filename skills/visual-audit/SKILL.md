---
name: visual-audit
description: Adversarial visual-layout audit of a Quarto `.qmd` or Beamer `.tex` deck. Flags overflow, font inconsistency, box fatigue, spacing, and alignment issues. Use when user says "visual audit", "check the layout", "does this overflow?", "look for visual issues", "audit the slides", or after reworking a deck's appearance. Does NOT check writing or pedagogy — pair with `/proofread` or `/pedagogy-review`.
argument-hint: "[QMD or TEX filename]"
allowed-tools: ["Read", "Grep", "Glob", "Write", "Task"]
---

# Visual Audit of Slide Deck

Perform a thorough visual layout audit of a slide deck.

## Steps

1. **Read the slide file** specified in `$ARGUMENTS`

2. **Resolve the path.** Decks live in `<course>/slides/wWW.D_<topic>.qmd`. If `$ARGUMENTS` is a
   bare name, glob `*-course/slides/` for it.

3. **Render and look at the PDF.** Every deck in this fleet is Quarto source with
   `format: beamer`, rendered straight to PDF — there is no HTML and no browser step.

   ```bash
   quarto render <course>/slides/wWW.D_topic.qmd --to beamer
   open <course>/slides/wWW.D_topic.pdf
   ```

   Read the render log for `Overfull \hbox` warnings; anything over 10pt is a finding. Then read
   the PDF page by page — overflow that LaTeX does not warn about is the most common real issue.

   A legacy `.tex` deck is compiled directly and checked the same way.

4. **Audit every slide for:**

   **OVERFLOW:** Content running past the bottom of the frame, tables or equations wider than
   `\textwidth`, images that push a slide over
   **FONT CONSISTENCY:** Ad-hoc `\small` / `\footnotesize` / `\tiny` where splitting the slide
   would do; inconsistent sizing across similar slides
   **BOX FATIGUE:** More than 2 callouts on one slide (INV-7); a callout used for a transitional
   remark that should be plain italic text; `.callout-important` on something that is not important
   **SPACING:** Blank lines between bullets that could be consolidated; figures without
   `fig-align: center`; `\vspace` used to paper over a slide that should be split
   **LAYOUT:** Missing section pages at conceptual pivots, missing framing sentence before a formal
   definition, semantic colors not used on binary contrasts
   **THEME COMPLIANCE:** Hardcoded hex colors instead of `ducrimson` / `dugold`; a real-data
   exhibit missing `\dusource{...}`; a per-deck preamble copy instead of the shared theme

5. **Produce a report** organized by slide with severity and recommendations

6. **Follow the spacing-first principle** (Beamer output — CSS is not available):
   1. Consolidate lists; remove blank lines between bullets
   2. Split the slide in two — the cheapest fix and usually the right one
   3. Move displayed equations inline
   4. Split into two columns with `:::: {.columns}`
   5. Reduce image width
   6. Targeted `\vspace{-Xem}`
   7. Last resort: `\dusmall` or a `fontsize` bump on the frame

   **Never recommend a CSS fix** — negative margins, `.smaller`, `font-size` overrides, `<span>`,
   or any class-based styling. Those are revealjs concepts; the Beamer writer drops them silently
   or errors. See `.claude/rules/content-invariants.md` INV-2.

7. **Check against the rules**, citing them by name in the report:
   - `.claude/rules/content-invariants.md` — INV-2 (no raw HTML), INV-3 (native callouts only),
     INV-5 (source + as-of on real-data exhibits), INV-7 (max 2 callouts per slide)
   - `.claude/rules/no-pause-beamer.md` — overlay commands
   - `.claude/rules/quality-gates.md` — score the findings against the deck rubric
   - `.claude/rules/tikz-measurement.md` — if the deck contains `tikzpicture` blocks
