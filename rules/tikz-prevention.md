---
paths:
  - "*-course/slides/**/*.qmd"
  - "*-course/**/figures/**/*.tex"
  - "slide_pipeline/_theme/*.tex"
---

# TikZ Prevention Rules

**Write TikZ that can't collide in the first place.** Complements
[`tikz-visual-quality.md`](tikz-visual-quality.md) (general standards) and
[`tikz-measurement.md`](tikz-measurement.md) (repair-time formulas). Load whenever you are
authoring or editing a `\begin{tikzpicture}` block.

> Adapted from Scott Cunningham's `tikz_rules.md` in [MixtapeTools](https://github.com/scunning1975/MixtapeTools),
> via `claude-code-my-workflow`. Used with attribution. Retargeted for `~/Courses/`, where TikZ
> lives inside Quarto `.qmd` decks rendered by the Beamer writer.

LaTeX does **not** warn on label-over-arrow overlaps, labels crossing shape boundaries, or arrows
crossing arrows. Every one of these bugs must be caught at authoring time or in review. These
rules shift the catch upstream.

---

## Rule P1: Explicit dimensions on **boxed** nodes (MANDATORY)

Every *boxed* text-bearing node — one drawn with `draw`, `fill`, or any shape style like
`rectangle`, `diamond`, `circle` with `draw`/`fill` — must declare its size explicitly. Implicit
sizing means the label can grow past the box edge without anyone noticing.

```latex
% BAD — node size grows silently with text length
\node[draw, rounded corners] (X) {Debt service coverage};

% GOOD — explicit box; text wraps or the author notices
\node[draw, rounded corners, minimum width=3.2cm, minimum height=1.0cm,
      text width=3.0cm, align=center] (X) {Debt service coverage};
```

Use either:

- `minimum width` + `minimum height` — for boxes whose size should not depend on the text.
- `text width` + `align=center` (or `left`) — for boxes whose height should grow with text.

`text width` is required for any multi-line content (anything containing `\\`).

### Scope — what P1 does **not** cover

Plain labels, axis ticks, axis titles, and free-floating annotations (`\node[above] {label}`,
`\node[below, font=\footnotesize] at (\x, -0.1) {\x}`) are intentionally **not** subject to P1.
Forcing dimensions on them would make every axis tick a syntax burden.

For those unboxed labels, correctness is enforced by P4 (directional keywords) and by the gap and
boundary formulas in [`tikz-measurement.md`](tikz-measurement.md).

---

## Rule P2: Coordinate map comment (MANDATORY for ≥3 nodes)

For any diagram with three or more nodes, precede `\begin{tikzpicture}` with a comment block
listing the named coordinates and a one-line intent sentence. This is the reader's legend; it also
forces the author to think in absolute coordinates rather than relative drift.

```latex
% Diagram: Capital stack — equity absorbs first loss, senior debt paid first.
% Coordinates: (x, y)
%   SENIOR at (0, 0)   -- bottom of stack, paid first
%   MEZZ   at (0, 1.2) -- middle tranche
%   EQUITY at (0, 2.4) -- top of stack, first loss
\begin{tikzpicture}
  \node (SENIOR) at (0, 0) {Senior debt};
  ...
\end{tikzpicture}
```

---

## Rule P3: `scale=X` alone is banned — scale nodes with it

The real failure mode is **asymmetric scaling**: `scale=0.8` shrinks coordinates but *not* text.
A 2 cm gap becomes 1.6 cm; the 1.2 cm label that fit before now overlaps. This silently produces
the exact collisions the measurement rules exist to prevent.

**Ban.** `\begin{tikzpicture}[scale=X]` with no accompanying node scaling.

**Allowed — the symmetric forms.** These scale coordinates *and* nodes together, so gap and label
geometry survives:

```latex
% Full-width diagrams — recommended default in tikz-visual-quality.md
\begin{tikzpicture}[scale=1.1, every node/.style={scale=1.1}]

% Or use transform shape to scale node contents with coordinates
\begin{tikzpicture}[scale=0.85, transform shape]
```

Grep for violations across a course's decks:

```bash
grep -rn 'begin{tikzpicture}\[scale=' <course>/slides/*.qmd | grep -v 'every node\|transform shape'
```

---

## Rule P4: Directional keyword on every edge label

Every label attached to an edge must carry a positional keyword (`above`, `below`, `left`,
`right`, or a compound). Bare `node {label}` places text *on* the arrow — reliably collides,
silently compiles.

```latex
% BAD — label sits on the arrow line
\draw[->] (A) -- (B) node[midway] {refinance};

% GOOD — explicit direction
\draw[->] (A) -- (B) node[midway, above] {refinance};
```

| Arrow orientation | Preferred keyword |
|-------------------|-------------------|
| Horizontal | `above` or `below` |
| Vertical | `left` or `right` |
| Diagonal | side with more whitespace |
| Curved (`bend left/right`) | `above` on the outside of the bend |

For parallel arrows, stagger labels: use `pos=0.3` on one and `pos=0.7` on the other, or alternate
`above`/`below`.

---

## Rule P5: Reusable diagrams belong in the shared theme

The upstream template shipped a `templates/tikz-snippets/` gallery. **This fleet has no snippet
gallery**, and a course must not grow one — see *The Toolchain Lives at `~/Courses/`* in
`CLAUDE.md`. If a diagram pattern is worth reusing, it goes in `slide_pipeline/_theme/` as a
`\newcommand` (or, if a gallery is ever warranted, in `slide_pipeline/templates/tikz-snippets/`)
so every course inherits it. Never inside `<course>/slides/`.

Writing a novel diagram from scratch is fine, but it must satisfy P1–P4 *and* the measurement
rules.

---

## Rule P6: One tikzpicture per idea

A single `\begin{tikzpicture}` should encode one idea. If you need to show a sequence (stepwise
reveal, before/after comparison), use multiple tikzpictures across multiple slides rather than one
tikzpicture overloaded with conditionals or overlay layers. This also satisfies the no-overlays
invariant (INV-6 in [`content-invariants.md`](content-invariants.md)).

Keeping each diagram small is what makes the measurement rules tractable.

---

## Enforcement

Enforcement is by review — there is no automated pre-check:

- The `tikz-reviewer` agent cites these rules by name when reporting CRITICAL/MAJOR issues.
- `/visual-audit` and `/slide-excellence` check P1, P3, and P4 while reading a deck.
- P2, P5, and P6 are reviewer judgment, not grep-checkable.
- Scoring is defined in [`quality-gates.md`](quality-gates.md): a label-overlap finding costs −5,
  which is typically the symptom of a P1/P3/P4 violation that reached production.
