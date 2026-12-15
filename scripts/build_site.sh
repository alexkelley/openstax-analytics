#!/usr/bin/env bash
# Assemble the published site in site/:
#   /        Observable Framework dashboard (dashboard/)
#   /docs/   dbt docs (only the docs app + metadata; no compiled SQL, run artifacts or data)
# Expects a built warehouse (dbt build) and the MetricFlow CLI at $MF.
set -euo pipefail
cd "$(dirname "$0")/.."
python scripts/export_dashboard_data.py
scripts/export_metrics.sh
(cd dashboard && npm ci --no-audit --no-fund && npm run build)
# Strict static analysis type-checks every model's SQL and records column-level lineage,
# which the docs site then shows.
dbt compile --profiles-dir . --target "${DBT_TARGET:-duckdb}" --static-analysis strict --generate-info-schema
dbt docs generate --profiles-dir . --target "${DBT_TARGET:-duckdb}"
rm -rf site && mkdir -p site/docs
cp -r dashboard/dist/. site/
cp target/index.html site/docs/
cp -r target/assets target/info_schema site/docs/
echo "site: $(du -sh site | cut -f1) (dashboard + docs/)"
