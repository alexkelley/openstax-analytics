#!/usr/bin/env bash
# Build the dbt docs site into site/ with only the files the docs app needs.
# target/ also holds compiled SQL, run artifacts and seed snapshots; none of that is
# copied. Run in CI so the site carries no local paths.
set -euo pipefail
cd "$(dirname "$0")/.."
dbt docs generate --profiles-dir . --target "${DBT_TARGET:-duckdb}"
rm -rf site && mkdir -p site
cp target/index.html site/
cp -r target/assets target/info_schema site/
echo "docs site: $(du -sh site | cut -f1) in site/"
