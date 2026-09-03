---
paths:
  - "CLAUDE.md"
  - "MEMORY.md"
  - "*/README.md"
  - "*-course/CLAUDE.md"
  - ".claude/skills/*/SKILL.md"
  - ".claude/rules/*.md"
  - ".claude/agents/*.md"
alwaysApply: false
---

# Summary–Body Parity (anti–whack-a-mole)

**When editing any summary paragraph, do NOT apply surgical word-level fixes.** Summaries drift
from their bodies when the body changes but the summary is not re-verified. Surgical edits to the
flagged phrase almost always introduce a new drift elsewhere in the same paragraph.

> Adapted from `claude-code-my-workflow`, where the originating incident was three consecutive
> review-bot findings on the same CHANGELOG opening paragraph.

## What counts as a "summary paragraph"

- The `CLAUDE.md` section ledes — especially the bolded one-line rule that opens a section, and
  the *Last updated* line at the bottom
- A pipeline `README.md` tagline and section ledes
- `MEMORY.md` entry headlines (the single-sentence summary before the prose)
- Skill / rule / agent frontmatter `description:` fields
- A course `CLAUDE.md`'s file-inventory or artifact tables
- PR titles and `## Summary` blocks; commit message subject lines
- Any paragraph of the form "This does X. It does not do Y. Counts are Z." — the triple-claim
  shape is a drift magnet

## The protocol

When you edit a summary paragraph, or a reviewer flags one:

1. **Read the full body** the summary is summarizing. Not just the diff. The whole thing.
2. **Enumerate every substantive claim**: every noun list ("skills, rules, hooks"), every count,
   every superlative ("no new"), every inclusion/exclusion ("except X").
3. **Check each claim against the body.** For each, find the content that supports or refutes it.
4. **Edit the whole paragraph, not just the flagged phrase.**
5. **Re-scan for orphan references.** A claim removed from the summary must not survive in the
   body unreferenced, and vice versa.

## When to stop patching and rewrite

If the same summary paragraph is flagged **twice in a row** — even on different words — stop
patching and rewrite structurally. Two hits on one paragraph means the paragraph is the wrong
shape, not the wording.

**Rewrite bias:** prefer abstraction over specificity in summaries. A summary that makes zero
enumerative claims cannot drift.

| Drift-prone (specific) | Drift-proof (abstract) |
|------------------------|------------------------|
| "No new skills, no new rules, no new hooks" | "No new directories on disk" |
| "32 skills / 12 agents / 10 rules" | "On-disk inventory unchanged — see the README for counts" |
| "Edits to `.claude/agents/X.md` and `.claude/skills/Y/SKILL.md`" | "Existing infrastructure revised" |
| "Covers REAL 1700, 3010, 3367 and 4407" | "Covers every course under `~/Courses/`" |

The specific form is more informative when fresh but more likely to rot. The abstract form stays
true across edits.

## Why this matters here specifically

`CLAUDE.md` is long, heavily cross-referenced, and read at the start of every session. A stale
count or a superseded "no course has its own X" claim in a section lede is worse than no claim —
it is read as current policy. When a convention changes, the section lede is the first thing to
re-verify, not the last.
