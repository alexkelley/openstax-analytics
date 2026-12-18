# OpenStax Textbook Analytics

[![pipeline](https://github.com/alexkelley/openstax-analytics/actions/workflows/ci.yml/badge.svg)](https://github.com/alexkelley/openstax-analytics/actions/workflows/ci.yml) · **[Dashboard](https://alexkelley.github.io/openstax-analytics/)** · [dbt docs](https://alexkelley.github.io/openstax-analytics/docs/)

An analytics-engineering project over the source of OpenStax's open textbooks: load the
CNXML source into a warehouse, model it with dbt into a tested, documented star schema,
define metrics once, and build a dashboard and an AI Q&A layer that answer from those
governed definitions.

The three volumes of *University Physics* are analysed as **one course**: 44 chapters in
reading order (Vol 1 = chapters 1–17, Vol 2 = 18–33, Vol 3 = 34–44;
`dim_chapters.course_chapter_number`). Questions it answers: Which chapters lean on which
earlier chapters? Which sections depend most on concepts defined earlier? Where is a
term used before the course defines it? How does exercise coverage vary by chapter?

**Status:** phase 3 done: a Semantic Layer of 13 metrics, queried with MetricFlow, feeds
a public [dashboard](https://alexkelley.github.io/openstax-analytics/). Underneath: marts for
sections, concepts, exercises and a prerequisite graph across University Physics Vols 1–3,
105 checks (unit test, reconciliation with the printed books, strict SQL type-checking)
and column-level lineage in the docs. See the roadmap below.

## How it works

```
openstax/osbooks-university-physics-bundle   (sparse clone: collections + module CNXML, ~21 MB)
        │  loader/extract.py   parse → data/raw/*.jsonl, one file per raw table
        ▼
DuckDB  raw.*                  loader/load_duckdb.py (full refresh)
        │  dbt
        ▼
staging   stg_books, stg_chapters, stg_modules, stg_exercises, stg_figures,
          stg_glossary_terms, stg_term_mentions, stg_links
intermediate  int_exercises_numbered   chapter-wide problem numbers, as printed
              int_sections_ordered     reading order and course chapter numbers (1–44)
              int_concepts             glossary terms → concepts, homed at first definition
              int_concept_usage        where each concept appears in body text
marts     dim_books, dim_chapters, dim_sections, dim_concepts
          fct_exercises, fct_concept_usage
          mart_section_prerequisites   section → later section, weighted by shared concepts
          mart_section_metrics         size, practice and dependency per section
tests     keys, relationships, accepted values, a unit test of the usage rules, a
          reconciliation test against the printed books, and warning-level signals
metrics   Semantic Layer on mart_section_metrics: 13 metrics (simple, ratio, derived)
          → MetricFlow queries → dashboard headline tables
site      Observable Framework dashboard (/) + dbt docs with column lineage (/docs/)
```

### Metrics layer

Metrics are defined once, in the new dbt Semantic Layer YAML on `mart_section_metrics`
(`models/marts/_marts.yml`): counts and sums (sections, reading minutes, exercises,
concepts defined, prerequisite uses), ratios (`answer_coverage`,
`earlier_chapter_prerequisite_share`) and a derived metric (`exercises_per_section`). dbt v2's
own `dbt sl` needs a dbt platform account, so queries run locally with open-source
**MetricFlow** (`requirements-metricflow.txt`, its own venv since it brings dbt-core v1).
CI validates every metric against the warehouse, and the dashboard's headline numbers are
MetricFlow query results:

```
mf query --metrics sections,end_of_chapter_exercises,answer_coverage,earlier_chapter_prerequisite_share
mf query --metrics prerequisite_concepts,earlier_chapter_prerequisite_share \
         --group-by section__course_chapter_number
```

| Chapters | Sections | Exercises | Answer coverage | Prerequisite uses from earlier chapters |
|---|---|---|---|---|
| 44 | 314 | 4,646 | 50% | 86% (4,962 of 5,784) |

### Strict SQL analysis

dbt v2 can type-check every model's SQL (`--static-analysis strict`). It found three
issues DuckDB tolerates at run time but other warehouses wouldn't: `len()` on lists (now
`array_length()`), and timestamp-vs-date comparisons in the time spine. The site build
runs it on every push, and it also produces the column-level lineage shown in the docs.

### What the marts show (one 44-chapter course)

Sections are labelled by course chapter (44.7 = Vol 3 §11.7).

- **997 concepts** from 1,024 glossary entries (a term a later volume defines again stays
  one concept). 7,992 concept-section uses: 981 defining, 5,784 after definition (the
  prerequisite edges), 1,227 before the course defines the term.
- **The course reaches back:** 86% of prerequisite uses rely on an earlier chapter rather
  than earlier in the same chapter; 3,654 of 4,041 prerequisite edges cross chapters.
- **Strongest links between chapters:** §22.1 Electric Charge → §44.1, §39.4, §24.2;
  §2.1 Scalars and Vectors → §22.4; §15.1 Simple Harmonic Motion → §16.2, §16.4.
- **Most dependent sections:** §44.7 Evolution of the Early Universe (61 prerequisite
  concepts, 46 from earlier chapters), §40.6 quantum tunneling, §44.4 particle
  accelerators, §42.8 superconductivity.
- **Used before defined:** "speed of light" appears in 28 sections before the glossary
  defines it. Single-word terms ("work", "order", "system") are also everyday words, so
  `dim_concepts.term_word_count` lets analysis rank multi-word terms first.

### Known limits (stated, not hidden)

Terms are matched as whole words with a simple plural rule, after dropping a trailing
parenthetical ("binding energy (BE)" → "binding energy"). 16 concepts are never found in
their defining section's text: Greek letters (α-ray), mid-term parentheticals ("diverging
(or concave) lens") and curly apostrophes. A warning-level test lists them every run.

Current load (3 books): 44 chapters, 338 modules, 5,001 exercises, 1,287 figures,
1,024 glossary terms, 1,541 inline term mentions, 3,572 links.

### Data quality, by design

- **Composite keys.** CNXML element ids are unique only within a module, so every key is
  `book/module#element`. The reconciliation test proved why: counting `distinct note_id`
  undercounted Check Your Understanding items in two Vol 3 chapters (8 vs. 9, 2 vs. 3)
  because two sections reuse the same note id. Keyed by module, all chapters match.
- **Numbering derived in SQL.** The source stores end-of-chapter exercises unnumbered;
  the book numbers them chapter-wide by category (conceptual, problems, additional,
  challenge), section by section. `int_exercises_numbered` reproduces that with a window
  function, and the test checks the totals.
- **Reconciliation with the printed books.** `seeds/published_chapter_counts.csv` holds
  per-chapter counts verified against the OpenStax PDFs: sections, numbered exercises,
  exercises in the answer key, Check Your Understanding items. All 44 chapters match.
- **Expected warnings are explicit.** Cross-volume links are tested with
  `severity: warn`: they resolve only when every linked volume is loaded.

## Stack

- **dbt v2** with two targets: **DuckDB** (default, free, runs anywhere) and **Snowflake**
- Python loader (lxml) for the OpenStax CNXML source
- `duckdb` Python package pinned to the 1.5 series to match the driver bundled in dbt v2
- GitHub Actions runs `dbt build` on DuckDB for every push

## Run it

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
.venv/bin/python loader/extract.py                       # sparse-clones the source into data/src/
.venv/bin/python loader/load_duckdb.py
.venv/bin/dbt build --profiles-dir .                     # DuckDB, local file openstax.duckdb
.venv/bin/dbt build --profiles-dir . --target snowflake  # needs SNOWFLAKE_* env vars
```

Metrics and dashboard (Node 18+):

```bash
python3 -m venv .venv-mf && .venv-mf/bin/pip install -r requirements-metricflow.txt
DBT_PROFILES_DIR=$PWD .venv-mf/bin/mf query --metrics sections,answer_coverage --group-by section__book_slug
PATH=$PWD/.venv/bin:$PATH MF=$PWD/.venv-mf/bin/mf scripts/build_site.sh   # → site/
```

Snowflake uses key-pair authentication; set `SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER`,
`SNOWFLAKE_PRIVATE_KEY_PATH` (and optionally `SNOWFLAKE_ROLE`, `SNOWFLAKE_WAREHOUSE`,
`SNOWFLAKE_DATABASE`, `SNOWFLAKE_SCHEMA`).

## Roadmap

0. Scaffold: dbt project, DuckDB + Snowflake targets, CI. ✅
1. Loader + staging models, reconciled with the printed books (Vols 1–3). ✅
2. Marts, tests and docs for Volumes 1–3 (DuckDB). ✅ Docs site live on GitHub Pages.
   Snowflake load to follow.
3. Metrics layer (Semantic Layer + MetricFlow) and a public dashboard. ✅
4. AI Q&A over the metrics layer, with an evaluation set.

Next, before phase 4: reorganize the dashboard around two users (a student studying on
their own, an instructor planning a course) and make the volume a dimension again. Why
and how: [DECISIONS.md](DECISIONS.md), the project's decision log.

## Site

- **Dashboard:** https://alexkelley.github.io/openstax-analytics/ (prerequisites,
  concepts, exercises, method). [Observable Framework](https://observablehq.com/framework/)
  static site, source in `dashboard/`.
- **dbt docs:** https://alexkelley.github.io/openstax-analytics/docs/ (lineage graph with
  column-level lineage, model and column docs, tests).

`scripts/build_site.sh` exports dashboard data (MetricFlow queries + mart extracts, counts
and titles only), builds the dashboard, and adds the docs app with its metadata (no compiled
SQL, run artifacts or data). CI publishes it on every push to `main`, so it carries no
local paths.

## License

Code: MIT. Book content and anything derived from it: CC BY-NC-SA 4.0, by OpenStax.
See [LICENSE.md](LICENSE.md).
