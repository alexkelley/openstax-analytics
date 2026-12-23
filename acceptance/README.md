# Acceptance criteria

What "correct" means for each feature, in plain English, agreed before the feature is
built. [DECISIONS.md](../DECISIONS.md) says why we chose to build something. These files
say what it has to do. The dbt tests prove that it does.

| Feature | User | IDs | Status |
|---|---|---|---|
| [Chapter study plan](chapter-study-plan.md) | Student studying alone | `CSP-n` | Built |
| [Chapters for a topic](instructor-topic-chapters.md) | Instructor teaching by topic | `ITC-n` | Criteria agreed |

## How it works

1. **Write the criteria first.** They're committed before the model.
2. **Describe the result, not the SQL.** Someone who knows the subject but doesn't code
   should be able to answer "yes, that's right" or "no".
3. **Give each criterion a permanent ID.** A dropped criterion is marked retired, and
   its number isn't reused.
4. **Link each criterion to its proof.** Custom tests go in `tests/acceptance/` and
   start with the ID (`csp_01_...`). Generic and unit tests carry the ID in their
   description.
5. **Say when a test can't prove it.** Those are marked "manual review", with who
   checked and when.
6. **Leave pass/fail out of these files.** CI reports it on every push.
