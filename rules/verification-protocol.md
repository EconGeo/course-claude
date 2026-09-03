---
paths:
  - "*-course/slides/**/*.qmd"
  - "*-course/canvas/**"
  - "*-course/**/R/**/*.R"
  - "*-course/**/scripts/**/*.R"
  - "slide_pipeline/**"
  - "handout_pipeline/**"
  - "workbook_pipeline/**"
  - "syllabus_builder/**"
---

# Task Completion Verification Protocol

**At the end of EVERY task, verify the output actually works.** Evidence before assertions. A
rebuild that was not run is not a rebuild that succeeded.

## Slide decks

```bash
quarto render <course>/slides/wWW.D_topic.qmd --to beamer
```

1. Command exits 0 — read the output, do not assume
2. PDF exists beside the source, non-zero size, and its mtime is from this render
3. Page count is roughly what the source implies (a deck that silently lost half its frames still
   "renders")
4. Scan the render log for `Overfull \hbox` and `Underfull` warnings; anything over 10pt is a
   finding
5. Open it and look: `open <course>/slides/wWW.D_topic.pdf`
6. Every figure displays — a missing image often renders as a blank box, not an error
7. Every real-data exhibit shows its source and as-of date (INV-5)

Whole course at once: `slide_pipeline/render_slides.py <course>/slides`

## Handouts, worksheets, and everything else a course publishes

```bash
slide_pipeline/build_course.py <course-dir>
```

1. Every `{src, out}` pair in `build_manifest.yaml` produced a PDF
2. Output filenames match what is already uploaded to Canvas — a renamed `out` breaks every
   existing link and the Canvas file id
3. Open at least the ones that changed

## Excel workbooks

1. `.xlsx` created, non-zero size
2. Open it — formulas evaluate, no `#REF!` or `#VALUE!`
3. Student and complete versions both built, and the student version's input cells are actually
   blank

## Syllabus

```bash
python3 ~/Courses/syllabus_builder/build_syllabus.py <spec.yaml> -o out.docx --pdf
```

1. `.docx` opens and still carries the DCB letterhead, boxed header block, and heading styles
2. The `--check` guard passes: Course Description matches `course_meta.yaml` verbatim
3. CRN, room, meeting time and term are the current term's, from the registrar
4. Schedule table matches `schedule_<year>_<term>.csv`

## R / Python scripts

1. Run it: `Rscript <course>/R/figures_topic.R`
2. Output files created with non-zero size
3. Spot-check magnitudes for plausibility — a cap rate of 45% is a bug, not a finding
4. If it refreshed a cache, the manifest's as-of dates advanced, and the decks that read that
   cache were re-rendered

## Canvas syncs

1. Re-run the sync — it must be idempotent and additive
2. Nothing was published that was not already published, nothing was un-published, nothing a human
   added in the Canvas UI was deleted
3. The sync's own verification step passed
4. No assignment reports `post_manually: false`

## Common Pitfalls

- **Assuming success.** Always verify output files exist AND contain the right content.
- **Stale cache.** A chart that renders fine can still be showing last year's data. Check the
  manifest's as-of, not just that the figure appeared.
- **A fresh clone has no PDFs.** Anything that reads built files off disk — a Canvas sync's file
  manifest, for one — needs the build to have run first.
- **Renaming a build output to tidy it up.** It breaks the Canvas file id and every link to it.

## Verification Checklist

```
[ ] Command run, exit code checked, log read
[ ] Output file created, non-zero, freshly stamped
[ ] No render errors; overfull boxes reviewed
[ ] Figures and exhibits display correctly, with source and as-of
[ ] Opened in a viewer to confirm visual appearance
[ ] Reported results — including anything that failed or was skipped
```
