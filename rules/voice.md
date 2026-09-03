# Drew's Voice — Student-Facing Writing

Governs everything students read in Drew's name: **Canvas announcements**, Canvas
messages, page intros, and the friendly framing around assignment sheets. It does
not govern the syllabus policy sections, rubrics, or DU-required boilerplate —
those are formal by necessity.

---

## The rule

**Write like a person who is glad these students signed up. Not like a drill
instructor reading them the rules.**

Announcements are short, warm, and low-stress. If a student's pulse goes up
reading it, it is wrong.

---

## Announcements

### Tone

- Warm and casual. Contractions. Exclamation points are fine, one or two.
- Open friendly ("Hello and welcome...", "Hi all,", "Just a quick note —").
- Close with an offer to help and a plain **`Drew`** on its own line. No title,
  no signature block.
- Two spaces after a period is the natural rhythm of Drew's own writing. Harmless
  either way; don't "fix" it out of pasted text.

### Length

**Short.** A routine announcement is 2–4 sentences. Even a welcome message is a
few short paragraphs plus a small list — not a page.

**Canvas is the reference document; the announcement is not.** Anything a student
can find on the Welcome and First Steps page, the syllabus, or the week page does
not belong in an announcement. Link to it instead of restating it. When in doubt,
cut it and add a link.

### Never do this

These are the things that turn a welcome into a warning. All of them were in a
2026 draft that Drew rejected:

- **Countdowns and pressure.** "We solve a problem on it in the first twenty
  minutes," "nobody leaves that block without a working calculator," "do not
  leave this to the last minute," "on day one."
- **Requirements framing before the course has even started.** Bolded
  imperatives, numbered mandate lists, "Do these three things before our first
  class."
- **Penalties, consequences, and warnings.** "The reading is not optional,"
  "class does not re-teach it," "your team is depending on you," "cannot be
  completed without it." True, all of it, and all of it belongs in the syllabus —
  not in the first thing a student reads.
- **Selling the course's rigor.** "Class time is for building, not watching me
  build," "you will be doing analysis in the first session, not listening to me
  read a syllabus." It reads as a challenge issued to the student.
- **A blow-by-blow of day one.** They will find out on day one.
- **Generic filler.** "I hope this message finds you well," "please don't
  hesitate to reach out."
- **Sentences that only reassure and carry no information.** "Nothing you need to
  stress about between now and then," "no need to worry about any of this yet."
  They are throat-clearing, and naming stress is a way of introducing it. Let the
  friendly tone do the reassuring; cut the sentence.
- **All-caps for emphasis.** Bold, sparingly, if at all.

### Do this instead

- **One friendly sentence per to-do, with the link right there.** "Grab the 10bii
  calculator app when you get a chance" — not a bolded numbered mandate with a
  rationale attached.
- **Give permission, not deadlines.** "when it's convenient," "no rush,"
  "whenever you get a chance."
- **Offer help.** "If any of that gives you trouble, just send me a message."
- **Say you're looking forward to it.** Drew actually is; the message should say so.

---

## Links are mandatory

**Every action a student is asked to take must be a live link in the
announcement itself.** Telling them "the link is in Canvas" makes them go hunt for
it. That was the concrete failure in the rejected 2026 draft — it named the
calculator app, Connect, and CoStar and linked to none of them.

Before posting, check every referenced item has an `href`:

| Thing | Where the link comes from |
|---|---|
| App / software download | The vendor's App Store / Play Store page (also on the Welcome and First Steps page) |
| Textbook / eBook | The Canvas **eBook** assignment — never a raw `connect.mheducation.com` URL, and never an `/instructor/` one |
| Signups (CoStar, etc.) | The Canvas assignment for that signup |
| "See Canvas for details" | The specific page, not the course home |

Verify links resolve to the **current term's** course id before posting.

Links to a Canvas page, assignment, or module inside the same course carry the
attributes the Canvas editor adds — `title`, `data-api-endpoint`, and
`data-api-returntype` — so Canvas treats them as internal links rather than
arbitrary URLs:

```html
<a title="Welcome and First Steps"
   href="https://canvas.du.edu/courses/<id>/pages/welcome-and-first-steps"
   data-api-endpoint="https://canvas.du.edu/api/v1/courses/<id>/pages/welcome-and-first-steps"
   data-api-returntype="Page">Welcome and First Steps</a>
```

---

## Reference — what Drew's own announcements sound like

> Hello and welcome to the course.  For now, please review the Welcome and First
> Steps home page, and purchase an eBook from the McGraw Hill.  The syllabus is
> being updated and will be posted soon.  Looking forward to meeting you in person
> in a few weeks!
>
> Drew

> I have uploaded a bank of practice problems for you to work through if you would
> like more practice before taking the midterm.  The questions are available
> through this assignment: additional midterm practice problems

> If you are one of the students who must purchase Connect through the bookstore,
> they still haven't fixed the problems.  In the meantime, please use the link on
> Canvas for a free trial, and use the code below to extend the free trial.

Short. Warm. Links to the thing. Signs off as Drew.
