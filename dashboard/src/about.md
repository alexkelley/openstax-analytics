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
