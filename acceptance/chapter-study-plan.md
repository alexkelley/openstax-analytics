# Chapter study plan

**Status:** Criteria agreed 2026-12-22 (Alex). Built, except the test for CSP-4.

**Models:** `mart_chapter_study_plan`, `mart_chapter_prerequisite_terms`,
`mart_chapter_terms_used_later`. **Page:** `dashboard/src/study-plan.md`.

**User:** a student studying on their own with OpenStax, about to start a chapter.

**Question:** "What's my study plan for this chapter?"

**Worked example:** Vol 2 Chapter 10, Direct-Current Circuits. The criteria apply to
every chapter; this one is used to check them. Its figures below come from the data as
of 2026-12-22.

## Criteria

| ID | Criterion | Vol 2 Chapter 10 | Proven by |
|---|---|---|---|
| CSP-1 | A student can select any chapter in the course and get a plan. | It has a plan, as do the other 43 chapters | `csp_01_one_plan_per_chapter` |
| CSP-2 | The plan shows a rough time to read the whole chapter, and says it doesn't include exercises. | About 71 minutes | `csp_02_reading_time`; wording on the page: manual review |
| CSP-3 | The plan lists up to 10 key terms from earlier chapters that this chapter relies on. Terms used often here but not throughout the course come first, and each shows where it was taught. If there are none, it says so. | 10 of 51 candidates: "voltage" and "circuit" are in, "law" and "second" are out | `csp_03_terms_to_review_first`; message on the page: manual review |
| CSP-4 | The plan shows how many end-of-chapter exercises have answers in the answer key, out of the total. | 50 of 99 | To be written |
| CSP-5 | The plan lists up to 10 key terms taught in this chapter that later chapters rely on, those used in the most later chapters first. Ties go to the term used more in those chapters. If there are none, it says so. | 7 terms, "potential difference" first | `csp_05_terms_worth_learning_well`; message on the page: manual review |

"Key term" means a term in a chapter's Key Terms list.

## Known limits

- **Words with two meanings.** Terms are matched by spelling, not by meaning. "Node" is
  on the Chapter 10 list because standing waves define it, but in a circuit it means a
  junction. We accept this for now.
- **Everyday words still get through in a few chapters.** The ranking in CSP-3 pushes them
  down without a list of banned words. Vol 1 Chapter 2 has only 10 candidates, so "law" and
  "second" are both shown. A banned list would also remove "law" from Vol 1 Chapter 5,
  Newton's Laws of Motion, where it belongs.
- **CSP-5 favors widely used words.** That suits most chapters, but for Vol 1 Chapter 1 it
  puts "law" and "second" at the top.
- **Reading time is an average.** It assumes 238 words per minute. Studying physics is
  usually slower.

## Changes

| Date | Change | Why |
|---|---|---|
| 2026-12-22 | First agreed version | Alex's second draft, plus the ranking rule in CSP-3, the total in CSP-4 and the limit in CSP-5 |
| 2026-12-22 | Tie-breaker added to CSP-5; no list of banned words | In 15 chapters the 10th and 11th terms are used in the same number of later chapters |

The ranking rule was added because the draft defined an important term as one in a Key
Terms list. Every concept in the model already is, so that left 51 candidates for
Chapter 10 and no way to choose 10.
