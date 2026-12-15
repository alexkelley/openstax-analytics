# OpenStax Textbook Analytics

An analytics-engineering project over the source of OpenStax's open textbooks: load the
CNXML source into a warehouse, model it with dbt into a tested, documented star schema,
define metrics once, and build a dashboard and an AI Q&A layer that answer from those
governed definitions.

Questions it will answer: Which sections depend most on concepts defined elsewhere?
Where is a term used before the book defines it? How does exercise coverage vary by
chapter? Which concepts do the physics volumes share?

**Status:** phase 1 done: loader + staging models for University Physics Vols 1–3,
reconciled chapter by chapter with the printed books. See the roadmap below.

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
tests     keys, relationships, accepted values, and a reconciliation test against
          the published per-chapter counts
```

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
2. Marts, tests and docs for Volumes 1–3; dbt docs site on GitHub Pages.
3. Metrics layer and a public dashboard.
4. AI Q&A over the metrics layer, with an evaluation set.

## License

Code: MIT. Book content and anything derived from it: CC BY-NC-SA 4.0, by OpenStax.
See [LICENSE.md](LICENSE.md).
