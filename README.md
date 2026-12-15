# OpenStax Textbook Analytics

[![pipeline](https://github.com/alexkelley/openstax-analytics/actions/workflows/ci.yml/badge.svg)](https://github.com/alexkelley/openstax-analytics/actions/workflows/ci.yml) · [dbt docs](https://alexkelley.github.io/openstax-analytics/)

An analytics-engineering project over the source of OpenStax's open textbooks: load the
CNXML source into a warehouse, model it with dbt into a tested, documented star schema,
define metrics once, and build a dashboard and an AI Q&A layer that answer from those
governed definitions.

Questions it will answer: Which sections depend most on concepts defined elsewhere?
Where is a term used before the book defines it? How does exercise coverage vary by
chapter? Which concepts do the physics volumes share?

**Status:** phase 2 done (DuckDB): marts for sections, concepts, exercises and a
prerequisite graph across University Physics Vols 1–3; 100 checks including a unit test
and a reconciliation with the printed books. See the roadmap below.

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
              int_sections_ordered     reading order within and across books
              int_concepts             glossary terms → concepts, homed at first definition
              int_concept_usage        where each concept appears in body text
marts     dim_books, dim_chapters, dim_sections, dim_concepts
          fct_exercises, fct_concept_usage
          mart_section_prerequisites   section → later section, weighted by shared concepts
          mart_section_metrics         size, practice and dependency per section
tests     keys, relationships, accepted values, a unit test of the usage rules, a
          reconciliation test against the printed books, and warning-level signals
```

### What the marts show (3 volumes)

- **997 concepts** from 1,024 glossary entries (some terms are defined in more than one
  volume). 7,992 concept-section uses: 981 defining, 5,784 after definition (the
  prerequisite edges), 1,227 before the book defines the term.
- **Strongest links across volumes:** Vol 1 §2.1 (vectors) → Vol 2 §5.4, §7.2, §5.3, §6.1;
  Vol 2 §5.1 (electric charge) → Vol 3 §6.4 and §11.1; Vol 1 §15.1 (oscillations) → Vol 3 §7.5.
- **Most dependent sections:** Vol 3 §11.7 Evolution of the Early Universe (61 prerequisite
  concepts, 31 from other volumes), §7.6 quantum tunneling, §11.4 particle accelerators,
  §9.8 superconductivity.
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

Snowflake uses key-pair authentication; set `SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER`,
`SNOWFLAKE_PRIVATE_KEY_PATH` (and optionally `SNOWFLAKE_ROLE`, `SNOWFLAKE_WAREHOUSE`,
`SNOWFLAKE_DATABASE`, `SNOWFLAKE_SCHEMA`).

## Roadmap

0. Scaffold: dbt project, DuckDB + Snowflake targets, CI. ✅
1. Loader + staging models, reconciled with the printed books (Vols 1–3). ✅
2. Marts, tests and docs for Volumes 1–3 (DuckDB). ✅ Docs site live on GitHub Pages.
   Snowflake load to follow.
3. Metrics layer and a public dashboard.
4. AI Q&A over the metrics layer, with an evaluation set.

## Docs site

**Live: https://alexkelley.github.io/openstax-analytics/**: lineage graph, model and
column docs, tests. Rebuilt and published by CI on every push to `main`.

`scripts/build_docs_site.sh` builds it into `site/`, copying only the dbt v2 docs app and
its metadata (no compiled SQL, run artifacts or data). It's built in CI so it carries no
local paths.

## License

Code: MIT. Book content and anything derived from it: CC BY-NC-SA 4.0, by OpenStax.
See [LICENSE.md](LICENSE.md).
