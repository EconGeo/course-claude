# canvas-sync

Push a local markdown assignment file to Canvas LMS. Handles create-or-update automatically.

## Trigger phrases
"push to Canvas", "sync assignment to Canvas", "publish assignment to Canvas", "upload to Canvas"

## Arguments
- `FILE` — path to the markdown assignment file (required; infer from context if inside a course dir)
- `--course COURSE_ID` — Canvas course ID (optional; infer from cwd if inside ~/Courses/COURSE-course/)
- `--publish` — publish immediately after push (default: leave as draft)
- `--dry-run` — show what would be sent, do not write to Canvas

## Course ID inference

If the user is working inside a course directory (e.g. ~/Courses/REAL1700-course/), infer the course by calling `list_courses` and matching on the directory name. Ask the user to confirm if ambiguous.

## Steps

1. **Identify course.** Call `list_courses`. Match cwd to course code. Confirm with user if needed.

2. **Read the markdown file.** Read the file at FILE.

3. **Parse frontmatter.** Look for YAML frontmatter at the top of the file:
   ```yaml
   ---
   due_date: 2026-03-14T23:59:00-07:00   # ISO 8601 or "Week 10 Friday 11:59pm"
   points: 100
   submission_type: online_upload         # or: online_text_entry, none
   ---
   ```
   If no frontmatter, ask the user for due date and points before proceeding.

4. **Convert markdown to HTML.** Strip frontmatter, then convert the body to HTML.
   Use this approach inline:
   ```python
   import markdown
   html = markdown.markdown(body, extensions=["tables", "fenced_code"])
   ```
   Tables, code blocks, and headings should all render correctly.

5. **Check for existing assignment.** Call `list_assignments` on the course. Look for a name match (case-insensitive).

6. **Create or update.**
   - If no match: call `create_assignment` with name, description_html, points_possible, due_at, submission_types, published=False
   - If match found: call `update_assignment` with the same fields
   Confirm with the user before updating an existing assignment.

7. **Publish (if --publish).** Call `publish_assignment` after create/update.

8. **Report.** Return the Canvas assignment URL. Example:
   > Assignment "Group Property Investment Analysis" synced to REAL1700.
   > Canvas URL: https://canvas.du.edu/courses/XXXX/assignments/YYYY
   > Status: unpublished (use --publish to go live)

## If --dry-run
Show the parsed fields (name, points, due date, HTML body length) without calling any Canvas tools. Let the user verify before syncing.

## Error handling
- Missing CANVAS_API_KEY → surface the config error, tell user to add token to ~/Courses/.mcp.json
- Network error → report the raw error; do not retry automatically
- Assignment description >100K chars → warn that Canvas may truncate
