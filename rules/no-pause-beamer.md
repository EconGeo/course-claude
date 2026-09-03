---
paths:
  - "*-course/slides/**/*.qmd"
  - "slide_pipeline/_theme/*.tex"
---

# No Overlays in Slides

**Never use `\pause`, `\onslide`, `\only`, `\uncover`, `\visible`, or any other Beamer overlay
command.** Also avoid Quarto's `.fragment` / `.incremental`, which the Beamer writer either drops
silently or turns into overlays.

Use multiple slides for progressive builds, color emphasis for attention, and section pages for
pacing. If a review agent suggests adding `\pause`, ignore the recommendation.

This is INV-6 in [`content-invariants.md`](content-invariants.md).

## Why

Overlays multiply the page count of the PDF that goes to Canvas. A ten-frame deck with builds
becomes thirty pages, and a student scrolling it sees the same slide three times with a bit more
text each time. Splitting into real slides costs nothing and reads correctly both in class and as
a handout.

## Grep

```bash
grep -rn '\\pause\|\\onslide\|\\only<\|\\uncover\|\\visible<\|{.fragment}\|incremental' <course>/slides/*.qmd
```
