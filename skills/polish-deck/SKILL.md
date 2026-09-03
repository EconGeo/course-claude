---
name: polish-deck
description: Repair and condense a Quarto→Beamer deck, or every deck in a course, without supervision. Runs the mechanical fixes, condenses over-long bullets with an agent, re-renders, and reports what changed. Use when the user says "polish this deck", "polish the course", "fix all the slides", "clean up REAL 1700's decks", or after drafting a new deck. It EDITS decks — Drew reviews the diff afterwards, not each change.
argument-hint: "[deck.qmd | course/slides] [--force]"
allowed-tools: ["Read", "Grep", "Glob", "Write", "Edit", "Bash", "Task"]
---

# Polish a deck, or a whole course

**This runs unattended and edits decks.** Drew reviews the diff at the end, not each change. That
is the deal: he asked for a command he can point at a course and walk away from.

Everything mechanical is already deterministic (`deck_fix`). The one judgment call — writing a
shorter bullet — is what the agent step exists for, and it is bounded by rules the worklist
carries with it.

---

## Step 1 — Refuse a dirty tree

```bash
git -C <course> status --porcelain -- slides
```

If anything is uncommitted under `slides/`, **stop and say so.** A clean baseline is the only
thing that makes the result reviewable, and this rewrites files. `--force` overrides, and the
user has to ask for it.

## Step 2 — Prep

```bash
~/Courses/slide_pipeline/deck_polish.py prep <target>
```

Applies every mechanical repair, re-renders, and writes one condensing worklist per deck to
`<course>/quality_reports/polish/`. Report the counts it prints.

If no worklists were written, skip to Step 5 — there is nothing to condense.

## Step 3 — Fill the worklists

**One agent per deck**, dispatched in parallel — a course of twenty decks is twenty independent
jobs with no shared state. Batch them so several run at once rather than one at a time.

Give each agent the worklist path and this brief:

> Fill in the `after` field for each bullet in `<path>.json`. Write the file back with the same
> structure — only `after` and `note` change.
>
> Aim for the phrase a student would write down. **Eight words that land beat five that do not.**
>
> Leave alone, with `after: ""` and a reason in `note`: regulatory and statutory names, program
> names, defined terms being introduced, dollar thresholds, checklist items that name a standard
> or database, and anything where shortening would cost a fact.
>
> **Never change a number, a claim, a citation, or what the slide asserts — only how it is said.**
> If a bullet cannot be shortened without losing content, leave it and say so.
>
> Do not edit the `.qmd`. Only the JSON.

The `guidance` field inside each worklist says the same thing, so an agent that reads only the
file still gets it.

## Step 4 — Apply

```bash
~/Courses/slide_pipeline/deck_polish.py apply <target>
```

Applies every filled worklist, re-renders, prints a before/after table. Each rewrite lands only
if its `before` still matches the deck exactly; a deck whose rewrites break the render is
restored byte-identical and reported.

## Step 5 — Report

State plainly:

- the before/after finding counts, per deck and total
- how many bullets were condensed, and how many the agents deliberately left
- **every deck that reverted**, and that it was restored unchanged
- what is left, by check — most of it will be L1 overflow and L2 dropped content, which mean the
  frame still holds more than a frame holds
- `git diff -- slides/` as the review command

**Tell Drew what to look for.** He is checking whether anything was lost, so point at the
condensed bullets specifically rather than the whole diff.

---

## What this never does

- Never rewrites a number, a claim, a citation, or a `\dusource`.
- Never invents a source for an unsourced exhibit — that fabricates a citation.
- Never deletes content to make a frame fit. Splitting a frame is a judgment call and is left
  to a person.
- Never commits. The diff is the deliverable.

## Related

- `/slide-excellence` — read-only multi-agent review, for a deck about to be taught.
- `deck_lint.py` — the 20 checks, on their own.
- `slide_pipeline/PLAN_deck_qa.md` — why the tooling is shaped this way, and what was tried
  and rejected.
