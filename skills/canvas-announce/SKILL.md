# canvas-announce

Draft and post a Canvas announcement to one or more DU courses.

## Trigger phrases
"post announcement", "draft announcement", "send announcement", "announce to class", "notify students about"

## Arguments
- `MESSAGE` — the message to announce (optional; will ask if omitted)
- `--course COURSE_ID_OR_CODE` — target course, e.g. "REAL1700" or a Canvas numeric ID. Default: ask.
- `--all` — post to all four active courses (REAL1700, REAL3010, REAL4407, CMGT4155)
- `--schedule DATETIME` — schedule for future posting (ISO 8601, e.g. "2026-03-14T08:00:00-07:00"); Canvas does not support draft announcements, so use --schedule to stage a post without sending it immediately
- `--subject TITLE` — override the auto-generated subject line

## Steps

1. **Identify target course(s).**
   - If --all: resolve all four active course IDs via `list_courses`
   - If --course given: resolve to Canvas ID via `list_courses`
   - If neither: ask "Which course? REAL1700 / REAL3010 / REAL4407 / CMGT4155 / all"

2. **Draft announcement text.**
   - If MESSAGE was provided: refine it (see Style guidelines below)
   - If no message: ask "What's the key message for this announcement?"
   - Generate a subject line if --subject not provided (2-8 words, specific)

3. **Convert to HTML.** Wrap body in `<p>` tags. Preserve any line breaks the instructor included.
   For lists, use `<ul><li>` tags. Keep formatting minimal.

4. **Show preview:**
   ```
   Subject: [title]
   To: [course name(s)]
   [announcement body text]
   ```
   Ask: "Post this? (y / edit / cancel)"

5. **Post.** For each target course, call `create_announcement`.
   - If --schedule: pass delayed_post_at
   - Report each: "Posted to REAL1700 → [Canvas URL]"

6. **Summary.** Return all Canvas URLs for confirmation.

## Style guidelines

Match Drew's voice: direct, professional, collegial, non-bureaucratic.

**Do:**
- Include specific dates, deadlines, room numbers, assignment names
- Keep it brief (2-4 sentences for routine updates; up to 2 short paragraphs for complex announcements)
- Use a specific subject line: "Group Project Proposal Due Friday Mar 14" not "Assignment Reminder"

**Don't:**
- Generic openers: "I hope this message finds you well"
- Redundant sign-offs: "Please don't hesitate to reach out"
- Excessive hedging: "You may want to consider possibly..."
- All-caps for emphasis — use bold if needed

## Example output
```
Subject: Group Property Proposal Due Friday, Mar 14 by 5 PM
To: REAL 1700: Fundamentals of Real Estate

Just a reminder that your group property approval proposal is due this Friday, March 14 by 5:00 PM on Canvas. Submit a brief paragraph (see the assignment instructions) describing your property, rationale, and preliminary investment thesis. No analysis proceeds without instructor approval — don't wait until the last minute.

Let me know if you have questions.
```
