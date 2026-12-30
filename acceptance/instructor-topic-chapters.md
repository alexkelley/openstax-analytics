# Chapters for a topic

**Status:** Criteria agreed 2026-12-23 (Alex); ITC-4 changed and the ITC-7 pass mark
agreed 2026-12-30. Built 2026-12-30.
Alex reviewed all 135 relevance ratings on 2026-12-30.

**User:** an instructor teaching topics from OpenStax, in whatever order suits the course
([decisions 005 and 006](../DECISIONS.md)).

**Question:** "Which chapters go with this topic?"

**Worked example:** Newton's Laws. The criteria apply to every topic; this one is used to
check them. The figures come from a prototype run on the data as of 2026-12-23.

## Criteria

| ID | Criterion | Example |
|---|---|---|
| ITC-1 | An instructor can pick any topic from the list and get at least one chapter. No chapter is listed twice. | Newton's Laws: 41 chapters |
| ITC-2 | Each chapter shows its volume and number, its title and its reading time. | Vol 1 ch 5, Newton's Laws of Motion, 70 minutes |
| ITC-3 | Chapters that teach the topic come first, then chapters with a section that also covers it, then chapters that only use it. Within each group, the most relevant come first. Ties go in reading order. | Vol 1 ch 5, ch 6, then ch 10 (also covers it, in §10.7), then ch 12 |
| ITC-4 | The first 5 chapters are shown, with an option to see the rest. With 5 or fewer, there is no such option. | 5 shown, 36 more; Inductance has 4 and no option |
| ITC-5 | Each chapter lists the numbers of its end-of-chapter questions on the topic that have answers in the book. Every chapter that teaches or also covers the topic has at least one. Any other chapter with none says so. | Vol 1 ch 5 has 41, ch 6 has 53 |
| ITC-6 | Each chapter shows up to three of the topic's key terms that put it on the list. | Vol 1 ch 16, Waves: "tension" first |
| ITC-7 | The chapters shown are relevant, measured against ratings made by people. No topic has a "not relevant" chapter in its first 3, or more than one in its first 5. Across all the first 5s, at least 90% are relevant or partly relevant. | Newton's Laws: all 5 relevant |

**Relevant** (ITC-3) is a weighted count: how often the chapter uses the topic's key terms,
with terms used throughout the course counting less. It is the rule CSP-3 uses.

**On the topic** (ITC-5):

- Conceptual questions and problems belong to a section. In a chapter that teaches or also
  covers the topic, they count if their section does.
- Additional and challenge problems mix the whole chapter, and the source files them all
  under its last section. They count if their text uses one of the topic's key terms.
- In a chapter that only uses the topic, every question is judged by its text.
- Key terms used in more than half of the course's chapters, such as "force", don't count
  as a match.

## What failure looks like

- A topic returns no chapters, or a reading time is empty.
- A chapter that teaches or also covers the topic has no questions.
- Electric Potential doesn't start with Vol 2 ch 7. A plain word count puts ch 10,
  Direct-Current Circuits, first.
- Interference and Diffraction leaves Vol 1 ch 16 out of the first 5. It has the section
  "Interference of Waves", but ranks low on the weighted count.
- Friction, Vol 1 ch 6, leaves out Problem 109 (blocks with a coefficient of friction,
  filed under §6.4) or includes Problem 93 (tension in a string).
- The chapters shown aren't relevant to the topic. This is the main risk.

## Checking relevance (ITC-7)

`seeds/topic_chapter_relevance.csv` rates chapters as relevant, partly or not relevant, with
a reason. It covers the first 10 chapters for 10 topics, one more for Quantum Mechanics,
where two chapters tied for tenth place, and all 44 chapters for Newton's Laws, to catch
any the ranking missed.

- **Relevant:** teaches the topic, develops it or directly applies it.
- **Partly:** has a useful example or a related idea, but isn't a chapter to teach it from.
- **Not relevant:** mentions it in passing, or uses the word in another sense.

Claude drafted the ratings on 2026-12-23 from the chapter text, without the scores in view,
though it had seen earlier rankings for four of the topics. A rating counts once
`reviewed_by` is filled in. Alex reviewed all 135 on 2026-12-30 and changed none. The ratings test the ranking and are never used to produce it.

The pass mark was chosen from the same ratings, so it guards against the ranking getting
worse. It doesn't show how well the ranking does on the 33 topics nobody rated.

## Known limits

- **Everyday and double meanings.** As in the study plan, terms are matched by spelling.
  "Radiation" in Temperature and Heat also finds nuclear radiation. Units
  named after people are the exception: "henry" counts only in lower case, so it doesn't find
  Henry Cavendish ([decision 009](../DECISIONS.md)).
- **Questions that don't name the idea** are missed when they're judged by text, such as
  "Repeat the preceding problem".
- **Question numbers are derived.** The source has none. 4,222 of the 4,646 were confirmed
  against the PDFs on 2026-12-23; no numbering errors were found in the rest that could be
  checked.

## Changes

| Date | Change | Why |
|---|---|---|
| 2026-12-30 | Examples updated: Newton's Laws has 41 chapters, Inductance 4 | Units named after people no longer match the people ([decision 009](../DECISIONS.md)) |
| 2026-12-30 | ITC-4 shows 5 chapters instead of 10; ITC-7 has a pass mark | Of the 100 chapters in ten first-10 lists, 24 were rated not relevant in the draft; in the first 5s, 2 of 50 ([decision 008](../DECISIONS.md)) |
| 2026-12-23 | First agreed version | Alex's draft, plus the weighted count, the question rules, the matching terms and the relevance ratings |
