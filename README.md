# OpenStax Textbook Analytics

An analytics-engineering project over the source of OpenStax's open textbooks: load the
CNXML source into a warehouse, model it with dbt into a tested, documented star schema,
define metrics once, and build a dashboard and an AI Q&A layer that answer from those
governed definitions.

Questions it will answer: Which sections depend most on concepts defined elsewhere?
Where is a term used before the book defines it? How does exercise coverage vary by
chapter? Which concepts do the physics volumes share?

**Status:** phase 0 (scaffold). See the roadmap below.

## Stack

- **dbt v2** with two targets: **DuckDB** (default, free, runs anywhere) and **Snowflake**
- Python loader for the OpenStax CNXML source (phase 1)
- GitHub Actions runs `dbt build` on DuckDB for every push

## Run it

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
.venv/bin/dbt build --profiles-dir .                     # DuckDB, local file openstax.duckdb
.venv/bin/dbt build --profiles-dir . --target snowflake  # needs SNOWFLAKE_* env vars
```

Snowflake uses key-pair authentication; set `SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER`,
`SNOWFLAKE_PRIVATE_KEY_PATH` (and optionally `SNOWFLAKE_ROLE`, `SNOWFLAKE_WAREHOUSE`,
`SNOWFLAKE_DATABASE`, `SNOWFLAKE_SCHEMA`).

## Roadmap

0. Scaffold: dbt project, DuckDB + Snowflake targets, CI. ✅
1. Loader + staging models for University Physics Volume 1.
2. Marts, tests and docs for Volumes 1–3; dbt docs site on GitHub Pages.
3. Metrics layer and a public dashboard.
4. AI Q&A over the metrics layer, with an evaluation set.

## License

Code: MIT. Book content and anything derived from it: CC BY-NC-SA 4.0, by OpenStax.
See [LICENSE.md](LICENSE.md).
