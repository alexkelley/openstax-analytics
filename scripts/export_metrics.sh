#!/usr/bin/env bash
# Query the Semantic Layer with MetricFlow and write the dashboard's headline tables.
# Totals for the course set by COURSE, and per chapter in course order. The dashboard's headline numbers come from these governed metric
# definitions, not from ad hoc SQL. MF is the MetricFlow CLI (own venv; see
# requirements-metricflow.txt).
set -euo pipefail
cd "$(dirname "$0")/.."
MF="${MF:-mf}"
export DBT_PROFILES_DIR="$PWD"
out=dashboard/src/data
mkdir -p "$out"
# MetricFlow reads the semantic manifest from the last dbt parse; make it this target's.
dbt parse --profiles-dir . --target "${DBT_TARGET:-duckdb}" > /dev/null
metrics=sections,reading_minutes,end_of_chapter_exercises,answered_exercises,answer_coverage,check_understanding_items,figures,concepts_defined,prerequisite_concepts,prerequisite_concepts_earlier_chapters,earlier_chapter_prerequisite_share,prerequisite_concepts_earlier_volumes,earlier_volume_prerequisite_share,concepts_used_before_definition,exercises_per_section
where="{{ Dimension('section__course_slug') }} = '${COURSE:-university-physics}'"
"$MF" query --metrics "$metrics" --where "$where" --csv "$out/course_metrics.csv" > /dev/null
"$MF" query --metrics "$metrics" --where "$where" --group-by section__course_chapter_number \
    --order section__course_chapter_number --limit 1000 --csv "$out/chapter_metrics.csv" > /dev/null
wc -l "$out"/course_metrics.csv "$out"/chapter_metrics.csv
