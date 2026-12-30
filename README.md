# OpenStax Physics Textbook Analytics

[![pipeline](https://github.com/alexkelley/openstax-analytics/actions/workflows/ci.yml/badge.svg)](https://github.com/alexkelley/openstax-analytics/actions/workflows/ci.yml) · **[Dashboard](https://alexkelley.github.io/openstax-analytics/)** · [dbt docs](https://alexkelley.github.io/openstax-analytics/docs/)

**Plan what to study, or what to teach, from OpenStax's three-volume *University Physics*.**
A tested dbt pipeline turns the books' source files into answers for two people:

| | Starts from | Gets |
|---|---|---|
| **A student** studying alone | [a chapter](https://alexkelley.github.io/openstax-analytics/study-plan) | terms to review first, reading time, exercises with answers, and terms later chapters rely on |
| **An instructor** | [a topic](https://alexkelley.github.io/openstax-analytics/topic-chapters) | the chapters that cover it, most relevant first, with reading time and the questions students can check |

[![Stacked bar chart of prerequisite concept uses in each chapter, for Volumes 1 to 3, colored by whether the concept was defined in the same chapter, an earlier chapter of the same volume, or an earlier volume. In Volume 3, most come from earlier volumes.](images/prerequisites-by-chapter.png)](https://alexkelley.github.io/openstax-analytics/)

**At a glance:** 44 chapters · 4,646 end-of-chapter exercises · 143 automated tests · 15 metrics
defined once in dbt's Semantic Layer · site and docs rebuilt on every merge

## Why I built it

Early in 2026, with AI agents suddenly good enough to act as a tutor, I started learning
college physics on my own time. I chose OpenStax because its open license let me reshape
the text around how I study. This project grew out of that: what can the book's own
structure tell a learner, or an instructor planning a course?

It can tell them what to review first: when a section relies on a concept taught earlier,
**86% of the time it comes from a previous chapter**, not the current one.

## Can you trust the numbers?

A dbt test compares every chapter with counts verified against the printed books. It caught a
real error: two Volume 3 chapters were each one practice item short, because the source reuses
the same ID in different sections. The query had run without errors and the totals looked
plausible. All 44 chapters now match, and the test runs on every change.
More in [Data quality, by design](#data-quality-by-design).

## How I worked with AI

I built this with Claude Code. For both features, the acceptance criteria came first, in plain
English, and automated tests check nearly all of them:

- [acceptance/](acceptance/) says what each feature has to do, and how each criterion is proven.
- [DECISIONS.md](DECISIONS.md) records the decisions that changed direction: who proposed each
  one, me or Claude, and what it replaced.

## How it works

```mermaid
flowchart LR
    source["OpenStax source<br/>(CNXML on GitHub)"] -->|Python loader| raw[("DuckDB<br/>raw tables")]
    subgraph dbt["dbt: 143 tests on every change"]
        staging[Staging] --> intermediate[Intermediate] --> marts[Marts] --> metrics["Semantic Layer<br/>15 metrics"]
    end
    raw --> staging
    marts -->|detail tables| site["Dashboard"]
    metrics -->|headline numbers| site
    dbt --> docs["dbt docs"]
```

### 1. Extract and load

| Step | What it does |
|---|---|
| `loader/extract.py` | Sparse-clones `openstax/osbooks-university-physics-bundle` (collections and module CNXML only, ~21 MB) and parses it into `data/raw/*.jsonl`, one file per raw table |
| `loader/load_duckdb.py` | Loads those files into DuckDB as `raw.*`, a full refresh each time |

### 2. Staging: the source, cleaned up

One model per kind of thing in the books: `stg_books`, `stg_chapters`, `stg_modules`,
`stg_module_text`, `stg_exercises`, `stg_figures`, `stg_glossary_terms`, `stg_term_mentions`,
`stg_links`.

### 3. Intermediate: the logic

| Model | What it works out |
|---|---|
| `int_exercises_numbered` | Chapter-wide problem numbers, as printed |
| `int_sections_ordered` | Reading order and position within each course |
| `int_concepts` | Glossary terms → concepts, each placed where it's first defined |
| `int_concept_usage` | Where each concept appears in the body text |
| `int_topic_sections`, `int_topic_terms`, `int_topic_chapter_usage`, `int_topic_chapters` | Topics → their sections, key terms and chapters |

### 4. Marts: ready to use

| Model | What it holds |
|---|---|
| `dim_books`, `dim_chapters`, `dim_sections`, `dim_concepts` | Dimensions |
| `fct_exercises`, `fct_concept_usage` | Facts |
| `mart_section_prerequisites` | Links from a section to the later sections that rely on it, weighted by shared concepts |
| `mart_section_metrics` | Size, practice and dependency per section |
| `mart_chapter_study_plan` | **Student:** reading time and practice per chapter |
| `mart_chapter_prerequisite_terms`, `mart_chapter_terms_used_later` | **Student:** the plan's two term lists |
| `mart_topic_chapters` | **Instructor:** chapters for each topic, ranked |
| `mart_topic_chapter_questions`, `mart_topic_chapter_terms` | **Instructor:** the questions and key terms for each of those chapters |

### 5. Tests, metrics and site

| Part | What it covers |
|---|---|
| Tests | Keys, relationships, accepted values, unit tests of the ordering and usage rules, acceptance tests for both features, a reconciliation with the printed books, and warning-level signals |
| Metrics | A Semantic Layer on `mart_section_metrics`: 15 metrics (simple, ratio, derived), queried with MetricFlow for the dashboard's headline tables |
| Site | An Observable Framework dashboard (`/`) and dbt docs with column lineage (`/docs/`) |

### A course is an ordered list of books

The course is defined in `seeds/courses.csv` and `seeds/book_registry.csv`. Here it's the three
volumes of *University Physics* read in order, so a Vol 3 section can depend on a Vol 1
definition. Labels use the printed reference ("Vol 2 §10.3").

### Metrics layer

Metrics are defined once, in the new dbt Semantic Layer YAML on `mart_section_metrics`
(`models/marts/_marts.yml`): counts and sums (sections, reading minutes, exercises,
concepts defined, prerequisite uses), ratios (`answer_coverage`,
`earlier_chapter_prerequisite_share`, `earlier_volume_prerequisite_share`) and a derived metric (`exercises_per_section`). dbt v2's
own `dbt sl` needs a dbt platform account, so queries run locally with open-source
**MetricFlow** (`requirements-metricflow.txt`, its own venv since it brings dbt-core v1).
CI validates every metric against the warehouse, and the dashboard's headline numbers are
MetricFlow query results:

```
mf query --metrics sections,end_of_chapter_exercises,answer_coverage,earlier_chapter_prerequisite_share,earlier_volume_prerequisite_share
mf query --metrics prerequisite_concepts,earlier_chapter_prerequisite_share \
         --group-by section__course_chapter_number
```

| Chapters | Sections | Exercises | Answer coverage | Prerequisite uses from earlier chapters | …from earlier volumes |
|---|---|---|---|---|---|
| 44 | 314 | 4,646 | 50% | 86% (4,876 of 5,693) | 43% (2,423 of 5,693) |

### Strict SQL analysis

dbt v2 can type-check every model's SQL (`--static-analysis strict`). It found three
issues DuckDB tolerates at run time but other warehouses wouldn't: `len()` on lists (now
`array_length()`), and timestamp-vs-date comparisons in the time spine. The site build
runs it on every push, and it also produces the column-level lineage shown in the docs.

### What the marts show

- **997 concepts** from 1,024 glossary entries (a term a later volume defines again stays
  one concept). 7,885 concept-section uses: 981 defining, 5,693 after definition (the
  prerequisite edges), 1,211 before the course defines the term.
- **The course reaches back:** 86% of prerequisite uses rely on an earlier chapter rather
  than earlier in the same chapter, and 43% on an earlier volume; 3,646 of 4,033
  prerequisite edges cross chapters.
- **Strongest links between chapters:** Vol 2 §5.1 Electric Charge → Vol 2 §7.2; Vol 1 §2.1
  Scalars and Vectors → Vol 2 §5.4; Vol 1 §15.1 Simple Harmonic Motion → Vol 1 §16.2, §16.4
  (7 shared concepts each).
- **Most dependent sections:** Vol 3 §11.7 Evolution of the Early Universe (60 prerequisite
  concepts, 45 from earlier chapters), Vol 3 §11.4 particle accelerators, Vol 3 §7.6 quantum
  tunneling, Vol 3 §7.5 the quantum harmonic oscillator.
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
.venv/bin/python loader/extract.py                       # sparse-clones the source, at the pinned commit, into data/src/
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
4. AI Q&A over the metrics layer, with an evaluation set. Not started.

Between phases 3 and 4 came the two features above, the chapter study plan and chapters for a
topic. ✅

## Site

- **Dashboard:** https://alexkelley.github.io/openstax-analytics/ (chapter study plan,
  chapters for a topic, prerequisites, concepts, exercises, method). [Observable Framework](https://observablehq.com/framework/)
  static site, source in `dashboard/`.
- **dbt docs:** https://alexkelley.github.io/openstax-analytics/docs/ (lineage graph with
  column-level lineage, model and column docs, tests).

`scripts/build_site.sh` exports dashboard data (MetricFlow queries + mart extracts: counts,
titles, key term names and question numbers, no book text), builds the dashboard, and adds the docs app with its metadata (no compiled
SQL, run artifacts or data). CI publishes it on every push to `main`, so it carries no
local paths.

## License

Code: MIT. Book content and anything derived from it: CC BY-NC-SA 4.0, by OpenStax.
See [LICENSE.md](LICENSE.md).
