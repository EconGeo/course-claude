---
name: commit
description: Stage, commit, push, open a PR, and merge to main. Use ONLY on explicit commit intent — user says "commit", "ship it", "push this", "open a PR", "merge to main", "let's commit this", or prefixes with `/commit`. Do NOT auto-invoke on vague end-of-task phrases ("we're done", "wrap up") — those require explicit confirmation first. Runs the standard commit-PR-merge cycle; never force-pushes or skips hooks.
argument-hint: "[optional: commit message]"
allowed-tools: ["Bash", "Read", "Glob", "Task"]
---

# Commit, PR, and Merge

Stage changes, verify quality gates, commit with a descriptive message, create a PR, and merge to main.

## Steps

### Step 0: Build Gate (Pre-Commit)

**Run before branching.** For every changed slide deck, confirm it still builds and holds its
content:

```bash
quarto render <changed-deck>.qmd --to beamer
~/Courses/slide_pipeline/check_overflow.py <changed-deck>.qmd
```

A deck that fails to render, or that `check_overflow.py` reports as overflowing, halts the commit.
The user may override with *"commit anyway"* or *"skip quality gate"*; record the override reason
in the commit body.

For changed handouts, workbooks, or a syllabus, run the matching build from
`.claude/rules/verification-protocol.md`.

Then spawn the **verifier** agent (via `Task` with `subagent_type=verifier`) on the changed files
and report pass/fail before committing.

> There is no `quality_score.py` and no `check-surface-sync.sh` in `~/Courses`. Earlier versions
> of this skill called both and halted on their output; they were upstream artifacts that never
> existed here, so the gates silently did nothing. Scoring rubrics live in
> `.claude/rules/quality-gates.md` and are applied by the review skills, not by a script.

### Step 1: Check current state

```bash
git status
git diff --stat
git log --oneline -5
```

### Step 2: Create a branch

```bash
git checkout -b <short-descriptive-branch-name>
```

### Step 3: Stage files

Add specific files (never use `git add -A`):

```bash
git add <file1> <file2> ...
```

Do NOT stage `.claude/settings.local.json` or any files containing secrets.

### Step 4: Commit with a descriptive message

If `$ARGUMENTS` is provided, use it as the commit message. Otherwise, analyze the staged changes and write a message that explains *why*, not just *what*.

```bash
git commit -m "$(cat <<'EOF'
<commit message here>
EOF
)"
```

### Step 5: Push and create PR

```bash
git push -u origin <branch-name>
gh pr create --title "<short title>" --body "$(cat <<'EOF'
## Summary
<1-3 bullet points>

## Test plan
<checklist>

🤖 Generated with [Claude Code](https://claude.com/claude-code)
EOF
)"
```

### Step 6: Merge and clean up

```bash
gh pr merge <pr-number> --merge --delete-branch
git checkout main
git pull
```

### Step 7: Report

Report the PR URL and what was merged.

## Important

- **Never skip Step 0.** It catches a deck that no longer renders, or one silently dropping content off the frame — the failure that reaches students. If the user insists on skipping, record their override reason in the commit message.
- Always create a NEW branch — never commit directly to main.
- Exclude `settings.local.json` and sensitive files from staging.
- Use `--merge` (not `--squash` or `--rebase`) unless asked otherwise.
- If the commit message from `$ARGUMENTS` is provided, use it exactly.
