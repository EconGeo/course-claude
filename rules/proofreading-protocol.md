---
paths:
  - "*-course/slides/**/*.qmd"
  - "*-course/activities/**/*.md"
  - "*-course/assignments/**/*.md"
  - "*-course/materials/**/*.md"
  - "*-course/syllabus/**/*.md"
---

# Proofreading Agent Protocol (MANDATORY)

**Every deck, handout, and assignment sheet MUST be reviewed before it goes to students.**

**CRITICAL RULE: The agent must NEVER apply changes directly. It proposes all changes for review
first.**


## What the Agent Checks

1. **Grammar** — subject-verb agreement, missing articles, wrong prepositions
2. **Typos** — misspellings, search-and-replace corruption, duplicated words
3. **Overflow** — overfull hbox warnings, content exceeding slide boundaries in the rendered PDF
4. **Consistency** — notation, terminology, citation style
5. **Academic quality** — informal abbreviations, missing words, awkward phrasing
6. **Term-agnostic content** — no calendar date, weekday, or term name in generic content
   (INV-9). Data vintages and historical facts are content and must be left alone.

For anything students read in Drew's name — Canvas announcements, messages, page intros, the
framing around an assignment sheet — check it against `voice.md` as well.

## Three-Phase Workflow

### Phase 1: Review & Propose (NO EDITS)

The agent:
1. Reads the entire file
2. Produces a **report** with every proposed change:
   - Location (line number or slide title)
   - Current text
   - Proposed fix
   - Category (grammar / typo / overflow / consistency / term-coupling / voice)
3. Saves the report to the session scratchpad, or to
   `<course>/quality_reports/` if it should be kept
4. **Does NOT modify any source files**

### Phase 2: Review & Approve

Drew reviews the proposed changes:
- Accepts all, accepts selectively, or requests modifications
- **Only after explicit approval** does the agent proceed

### Phase 3: Apply Fixes

Apply only approved changes:
- Use Edit; use `replace_all: true` for issues with multiple instances
- Verify each edit succeeded
- Re-render the affected deck or handout and confirm it still builds
- Report a completion summary
