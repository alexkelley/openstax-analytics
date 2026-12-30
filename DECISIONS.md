# Decision log

This project is built with an AI coding agent (Claude) involved in the design, planning
and code. This log records the design decisions that changed direction: what was
decided, why, who proposed it, and what it replaced. Changing direction as we learn is
how the project is meant to work, so the earlier choices stay here, marked as replaced,
not erased.

Each entry has a status: **Accepted** (decided, not built yet), **Built** (in the
code; the commits are listed), or **Superseded** (replaced by a later entry).

---

## 001 — Treat the three volumes as one 44-chapter course

- **Date:** 2026-12-15
- **Proposed by:** Alex
- **Status:** Superseded in part by [003](#003--a-course-is-an-ordered-list-of-books)
  (the single reading order stays; volume as a dimension comes back)
- **Commits:** `9756cb4`, `212930b`

**Context.** The first design analysed *University Physics* Vols 1–3 as three books.
Dependencies were measured between books: `prerequisite_concepts_other_books` and
`cross_book_prerequisite_share`, a "Strongest cross-volume links" table, and dashboard
cards for each volume.

**Decision.** Read the three volumes as one course. Chapters are numbered 1–44 in
reading order (`course_chapter_number`: Vol 1 = 1–17, Vol 2 = 18–33, Vol 3 = 34–44).
Cross-volume metrics became cross-chapter metrics
(`prerequisite_concepts_earlier_chapters`, `earlier_chapter_prerequisite_share`), and
sections are labelled by course chapter (37.4 = Vol 3 §6.4).

**Why.** The volumes are one physics sequence, and the question that matters is how
the course builds on itself. A book boundary is one kind of "earlier", not a different
kind of dependency. Headline: 86% of prerequisite uses rely on an earlier chapter.

**Looking back.** The decision was made before the users of the analysis had been
defined (see 002). The single reading order was right. Dropping the volume from the
labels and metrics turned out to cost the users something (see 003).

---

## 002 — Design the analysis for two users: a student studying on their own and an instructor planning a course

- **Date:** 2026-12-18
- **Proposed by:** Claude suggested framing the dashboard around one main user; Alex
  chose two
- **Status:** Accepted; scope narrowed by
  [004](#004--build-one-feature-per-user-starting-with-a-chapter-study-plan-and-write-its-acceptance-criteria-first)

**Context.** The dashboard described the book (prerequisite heatmap, most dependent
sections, exercise counts) but didn't help anyone make a decision. Each page showed
numbers without saying who would use them or what for.

**Decision.** Organize the site around two users, each with a landing page and views
built around their questions:

1. **A student studying on their own, already using OpenStax.** "What should I review
   before section N.k?" (a ranked list of earlier sections, naming the shared concepts),
   "How long will it take?", "Which terms might I not know yet?", "Which exercises can
   I check my answers on?", and later a study plan toward a target chapter.
2. **An instructor planning a course on OpenStax.** "If my course covers chapters X–Y,
   what do students need from outside that range?", "Can I skip or reorder chapter N?"
   (which later chapters depend on it), "How does the workload spread across a term?",
   "Where do I need to supplement?" (few answered exercises, terms used before they're
   defined).

Both paths should work for other OpenStax books later, not only *University Physics*.

**Why.** A defined user turns description into decisions. It explains why the project
is about textbooks. It also gives the AI Q&A layer (roadmap phase 4) its questions and
its evaluation set.

**Consequences.** Most answers come from the existing marts. New work: views built
around each question with inputs (pick a section, pick a chapter range); probably a
transitive-prerequisite model (a recursive CTE for everything a section depends on, not
only direct links) and a model of prerequisites that come from outside a chosen chapter
range. New metrics go in the Semantic Layer.

---

## 003 — A course is an ordered list of books

- **Date:** 2026-12-18
- **Proposed by:** Claude, after Alex asked whether 001 still held under 002's
  framing; Alex agreed
- **Status:** Built 2026-12-22 (branch `course-as-ordered-books`)

**Context.** 002's users think in volumes. A student reading Vol 2 looks for
"Vol 2 §5.3", not "22.3", and the course-chapter label means nothing in their copy of
the book. Instructors teach a volume at a time. The volumes match real courses (Vol 1 =
mechanics, waves and acoustics; Vol 2 = thermodynamics, electricity and magnetism;
Vol 3 = optics and modern physics, per the books' own unit titles). Their first question, "what do my Physics II
students need from Physics I?", crosses a volume boundary, which 001 had stopped
measuring.

**Decision.** Keep one reading order for the dependency analysis, and make the volume a
first-class dimension again:

- **Model:** a course is an ordered list of books. *University Physics* = Vols 1 → 2 →
  3. A one-book course (e.g. *Anatomy and Physiology*, *Chemistry*) is a course of one
  book. `seeds/book_registry.csv` already has `book_order`; add the course it belongs
  to, and calculate each section's position in the course from it, instead of the
  hard-coded 1–44 mapping.
- **Labels:** show the printed reference everywhere (book, chapter, section). Use the
  course position only for ordering and for deciding what "earlier" means.
- **Metrics:** bring back the cross-volume metrics *alongside* the cross-chapter ones,
  not instead of them. "From an earlier volume" answers the instructor's Physics I → II
  question. "From an earlier chapter" still serves the student.
- **Dashboard:** filter and group by volume. The instructor picks a volume or a chapter
  range. The student sees which volume each prerequisite comes from.
- **No site code assumes** "44 chapters" or the *University Physics* volume mapping.

**Why.** It keeps what 001 got right, one dependency graph across the sequence, and
gives back what the users need: printed references and volume boundaries. It also
makes adding other OpenStax books mostly a matter of loading the data.

**As built.** `seeds/courses.csv` lists the courses, and `book_registry.csv` gives each
book its course, its order and its volume label. Two things weren't in the plan. Concepts
are now shared only within a course: before, the same word in two unrelated books would
have become one concept. And the site shows one course at a time (`COURSE` in the export
scripts); picking a course on the page can wait until a second one is loaded. The results
for *University Physics* didn't change: sections, concepts, uses and prerequisite links
all match the previous version row for row.

---

## 004 — Build one feature per user, starting with a chapter study plan, and write its acceptance criteria first

- **Date:** 2026-12-22
- **Proposed by:** Alex chose the study plan as the student feature and moved this work
  ahead of the rest of the roadmap; Claude proposed limiting the scope to one feature
  per user and writing the criteria before the model
- **Status:** Student feature built 2026-12-22 (branch `chapter-study-plan`); the
  instructor question is replaced by
  [005](#005--the-instructor-starts-from-a-topic-not-a-chapter-range)

**Context.** 002 listed about ten questions for two users, too many to build at once.
Claude first suggested a narrower student feature: what to review before one section.
Alex chose the chapter instead, because "what's my study plan for this chapter?" is the
question a student really asks.

The current data can't answer it well yet. For Vol 2 Chapter 10 (Direct-Current
Circuits), the chapter takes about 71 minutes to read. The prerequisite graph links it
to 33 sections in other chapters, about 6.5 hours of reading, and 23 of those share only
one concept with it. Some links are a different sense of the same word: "node" connects
Kirchhoff's rules to standing waves.

**Decision.**

- **Student (first):** "What's my study plan for this chapter?" Which parts go into the
  plan is settled by its acceptance criteria. Candidates: what to review first, the
  sections in order with reading time, terms to look up, and exercises with answers to
  check against.
- **Instructor (second):** "If I teach chapters X–Y, what do students need from outside
  them?"
- **Foundation for both:** the course model and printed references from 003.
- **Criteria first:** each feature starts with a file in [`acceptance/`](acceptance/),
  written in plain English and committed before the model. Each criterion has an ID,
  and the dbt tests that prove it carry that ID.
- **Not now:** a plan that spans several chapters, scheduling by date, skipping or
  reordering chapters, workload across a term, and other books.
- **Dropped from 002:** the model of everything a section depends on, directly or
  indirectly. Following every link gives a median of about 80 sections, too many to
  act on.

**Why.** Every existing check passes on this data, and a 33-section review list still
wouldn't help a student. The missing piece is an agreed definition of a good plan, and
that has to come before the SQL.

---

## 005 — The instructor starts from a topic, not a chapter range

- **Date:** 2026-12-23
- **Proposed by:** Alex (start from a topic; take the topics from the book's titles; rank
  the results by how much each chapter uses the topic's terms). Claude proposed keeping
  the topic list in seeds instead of the loader, and drafted it; Alex reviewed it
- **Status:** Topic list built 2026-12-23 (branch `instructor-topics`); the feature is
  accepted, not built, and its acceptance criteria come first

**Context.** 004 gave the instructor the question "If I teach chapters X–Y, what do
students need from outside them?" Alex pointed out that an instructor starts from a topic,
such as Newton's Laws, and wants the chapters that go with it. The model had no topics,
only key terms, and those don't stand in for them: no key term is called "Newton's Laws",
and the nearest, "newton", is mostly the unit.

**Decision.**

- **Two seeds.** `topics.csv` lists 43 topics distilled from the chapter and section
  titles. `topic_sections.csv` says which sections teach each one.
- **One primary topic per section**, so totals don't count a section twice. A section can
  also be listed under a second topic if an instructor assigning that topic would
  plausibly assign the section.
- **Topics join to key terms through the section** that defines the term, so topic names
  are never matched against the text.
- **Long result lists are fine if they're ranked.** Vectors are used almost everywhere,
  and the list should say so. The ranking rule is settled in the acceptance criteria.

**Why seeds, not the loader.** The raw tables hold what the books say. Grouping titles
into topics is a judgment, so it belongs in a file that people can review and tests can
check. The chapter introductions were considered as a source too, but the section titles
are more specific.

**Consequences.** Another course needs its own topic list. The chapter-range question from
004 may return as a second step: what students need before a topic's chapters.

---

## 006 — The two users differ in how they move through the book

- **Date:** 2026-12-23
- **Proposed by:** Alex
- **Status:** Accepted; guides the instructor feature and the website

**Context.** 002 named two users but didn't say what makes their needs different. Without
that, both sets of pages could end up showing the same thing.

**Decision.**

| | Student | Instructor |
|---|---|---|
| **Committed to** | Reading the whole text, in order | Teaching topics from the OpenStax text |
| **Moves through it** | Chapter by chapter | Wherever a topic is covered |
| **Wants** | To save time and focus on the concepts that carry over from earlier chapters and on to later ones | To find where a topic is covered |
| **Starts from** | A chapter | A topic |

**Why.** This is a choice, not a finding: some students skip around, and some instructors
teach straight through. Drawing the line here lets one data source answer two different
questions, so the site can tell two stories.

**Consequences.** The study plan (004) already fits the student: terms to review first are
what carries over, and terms used later are what carries on. The instructor's results are
ordered by relevance to the topic, not by reading order.

---

## 007 — Pin the source text, and test relevance against ratings made by people

- **Date:** 2026-12-23
- **Proposed by:** Alex (a reviewed relevance table); Claude (pin the source, use the
  ratings only as a test)
- **Status:** Pin built 2026-12-23 (branch `instructor-topics`); ratings drafted, waiting
  for Alex's review

**Context.** For a topic, the main way to fail is to list chapters that have little to do
with it, and no count or null check catches that. Alex proposed rating chapters by hand,
since the books change rarely. Checking that turned up a gap: the loader read whatever
text OpenStax had published that day, so a rating or a result could go out of date without
any change on our side.

**Decision.**

- **Pin.** `book_registry.csv` names the commit of the OpenStax source to load, and a test
  fails if the loaded text is from another one.
- **Ratings.** `topic_chapter_relevance.csv` holds a rating, a reason and the commit it was
  made at. A test warns when the pin moves on.
- **Ratings test the ranking and don't feed it.** A list built from the ratings would always
  agree with them, and would say nothing about the topics nobody rated.

**First result.** Against the draft ratings, 49 of the 100 chapters in ten top-10 lists are
relevant, 27 partly and 24 not. Newton's Laws and Vectors have none in the last group;
Quantum Mechanics has 6. Always showing 10 chapters pads the list for a narrow topic. What
to do about it is decided after the review.

---

## 008 — Show five chapters for a topic, and set the pass mark for relevance

- **Date:** 2026-12-30
- **Proposed by:** Claude (five chapters, the pass mark); agreed by Alex
- **Status:** Built 2026-12-30 (branch `instructor-topics`). Alex reviewed all 135 ratings the same day and changed none, so the figures
  below stand

**Context.** 007 found that always showing 10 chapters pads the list for a narrow topic: 24
of the 100 chapters shown were rated not relevant.

**Options.** "Useful" means relevant or partly relevant.

| Option | Useful | Worst topic | Relevant chapters behind "see the rest" |
|---|---|---|---|
| Show 10 | 76% | 40% | 0 |
| Up to 10, dropping scores under 30 unless a section covers the topic | 91% | 60% | 3 |
| **Show 5** | **96%** | **80%** | **12** |

**Decision.**

- **Show 5**, with an option to see the rest (ITC-4). It is easy to explain and has no
  score cutoff tuned to these ratings.
- **Pass mark** (ITC-7): no "not relevant" chapter in a topic's first 3, at most one in its
  first 5, and at least 90% useful across all the first 5s.
- **Only reviewed ratings count.** A separate test warns about chapters in the first 5s
  whose rating nobody has signed.

**Consequences.** Broad topics pay for it: Newton's Laws and Vectors each have three
relevant chapters from their first 10 behind the option. The pass mark was chosen from the
ratings it is measured against, so it catches a ranking that gets worse and says nothing
about the 33 unrated topics.

---

## 009 — Units named after people count only in lower case

- **Date:** 2026-12-30
- **Proposed by:** Claude; Alex approved fixing the "henry" match, and Claude widened the
  fix to every unit named after a person
- **Status:** Built (branch `instructor-topics`)

**Context.** Terms are matched by spelling, ignoring case. For Inductance, "henry" the unit
matched Henry Cavendish and William Henry Bragg, so Gravitation and Diffraction were in its
first 5. The same thing happened with other units: 302 of the 320 mid-sentence matches for
"newton" were capitalized, mostly Newton's laws and Newton himself.

**Decision.** `units_named_after_people.csv` lists these units, and they match in lower case
only. Written out, a unit is in lower case, so this is the books' own convention.

**Effect.** Two of the 43 first-5 lists changed: Inductance lost its two wrong chapters, and
Magnetic Fields and Forces lost Vol 2 ch 6. No list for a rated topic changed. In the study
plan, 8 of the 43 "review first" lists and 6 of the 43 "worth learning well" lists changed.

**Limit.** A unit that starts a sentence isn't counted. Other double meanings remain ("node").
