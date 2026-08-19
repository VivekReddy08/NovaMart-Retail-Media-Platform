#!/usr/bin/env bash

set -euo pipefail

PROJECT_ID="novamart-retail-media"
TEST_FILE="tests/data_quality.sql"

echo "=========================================="
echo "DATA QUALITY VALIDATION"
echo "=========================================="

echo "Running: $TEST_FILE"

FAILED_COUNT=$(bq query \
  --project_id="$PROJECT_ID" \
  --use_legacy_sql=false \
  --format=csv \
  < "$TEST_FILE" \
  | tail -n +2 \
  | awk -F',' '$4 == "false" {count++} END {print count+0}')

if [ "$FAILED_COUNT" -gt 0 ]; then
    echo
    echo "FAILED: $FAILED_COUNT data quality check(s) failed."
    exit 1
fi

echo
echo "SUCCESS: All data quality checks passed."
