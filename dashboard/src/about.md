# Method & metrics

## Pipeline

1. **Extract:** a Python loader sparse-clones the OpenStax source
   ([osbooks-university-physics-bundle](https://github.com/openstax/osbooks-university-physics-bundle)),
   parses the CNXML collections and modules, and writes raw tables.
2. **Model:** dbt v2 on DuckDB: staging → intermediate → marts (sections, concepts,
   exercises, concept usage, prerequisite graph). Full lineage in the [dbt docs](./docs/).
3. **Test:** 143 tests, including acceptance tests for the chapter study plan and the chapters for a
   topic, unit tests of the
   ordering and usage rules, and a reconciliation of
   every chapter with the printed books (sections, exercises, answers, Check Your
   Understanding items), plus strict SQL type-checking.
4. **Metrics:** defined once in dbt's Semantic Layer and queried with MetricFlow; this
   site's headline numbers are those query results.

## What is dbt?

**The problem.** SQL is often scattered across scripts, dashboards, pipeline tools and
spreadsheets, which makes tracing a dashboard number back to its source time-consuming and
error-prone. dbt consolidates that SQL into one logical file structure, makes automated testing
routine, and generates an interactive lineage graph. Together these help people trust the data.

dbt (data build tool) is the transformation layer of a modern ELT pipeline. Once raw data is in
a warehouse with a query engine (e.g. Snowflake, BigQuery, Redshift, DuckDB), you write each
transformation as a SQL `SELECT` in its own file. dbt builds the tables and views for you, and
works out the run order from the `ref()` calls between models.

On top of that comes the workflow typical of professional software engineering. In this project:

- **Version control:** every model, test and metric definition is in
  [one git repository](https://github.com/alexkelley/openstax-analytics).
- **Automated tests:** 143, including every chapter's counts reconciled with the printed books.
- **Documentation:** the [dbt docs](./docs/) and their column-level lineage are generated from the code.
- **Continuous integration:** the full pipeline runs on every pull request, before it merges.
- **More than one target:** DuckDB runs everything here. The project is also configured for
  Snowflake, and CI checks that it parses, but it hasn't been loaded there yet.

dbt doesn't move or store data; the warehouse does the compute.

**Proof from this project.** An automated test compares each chapter's section, exercise and
answer counts with the printed books. It caught a real error: two Volume 3 chapters were each one
practice item short, because the source reuses the same ID in different sections. The query had
run without errors and the totals looked plausible. With the key fixed, all 44 chapters match, and
the test runs on every change. Each check like this gives people another reason to trust the numbers.

## A course is an ordered list of books

A course is an ordered list of books. Here it's *University Physics* Vols 1 → 2 → 3.
"Before" and "after" follow that one reading order, so a Vol 3 section can rely on a Vol 1
definition. Labels always use the printed reference ("Vol 2 §10.3"); the position in the
course is only used for ordering.

## Metrics

Metrics are queried for the whole course and per chapter, in course order.

| Metric | Definition |
|---|---|
| `sections` | Teaching sections, chapter introductions included |
| `reading_minutes` | Body words ÷ 238 words per minute |
| `end_of_chapter_exercises` | Numbered exercises at chapter end |
| `answered_exercises` | Of those, answered in the book's answer key |
| `answer_coverage` | answered ÷ end-of-chapter exercises (ratio) |
| `exercises_per_section` | end-of-chapter exercises ÷ sections (derived) |
| `concepts_defined` | Concepts whose first definition is in the section |
| `prerequisite_concepts` | Concept uses relying on a definition from an earlier section |
| `prerequisite_concepts_earlier_chapters` | …where that definition is in an earlier chapter |
| `earlier_chapter_prerequisite_share` | earlier-chapter ÷ all prerequisite uses (ratio) |
| `prerequisite_concepts_earlier_volumes` | …where that definition is in an earlier volume |
| `earlier_volume_prerequisite_share` | earlier-volume ÷ all prerequisite uses (ratio) |
| `concepts_used_before_definition` | Concept uses that come before the first definition |

## How concepts are matched

Glossary terms are matched in body text as whole words, case-insensitive, with a simple
plural rule, after dropping a trailing parenthetical ("binding energy (BE)" → "binding
energy"). End-of-chapter review and summary blocks are excluded from the text.

**Known limits.** 16 terms can't be found in their defining section's text: Greek
letters (α-ray), parentheticals inside the term ("diverging (or concave) lens") and
curly apostrophes. A warning-level test lists them on every run. Single-word terms
are also everyday words, so their "used before definition" counts include informal uses.

## License

Derived from OpenStax *University Physics* Vols 1–3 (Rice University), licensed
[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). The data on this site
(counts, section titles, glossary term names) is shared under the same license. No book
text is published. This project is not affiliated with or endorsed by OpenStax. Code: MIT.
