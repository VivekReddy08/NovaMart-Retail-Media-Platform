#!/usr/bin/env bash

set -euo pipefail

# ==========================================
# CONFIGURATION
# ==========================================

PROJECT_ID="${PROJECT_ID:-novamart-retail-media}"
BUCKET="${BUCKET:-gs://novamart-retail-media-raw}"
BRONZE_DATASET="${BRONZE_DATASET:-retail_bronze}"

PIPELINE_NAME="novamart_retail_media_pipeline"
ENVIRONMENT="${ENVIRONMENT:-dev}"

# ==========================================
# PIPELINE RUN METADATA + LOGGING
# ==========================================

RUN_ID=$(date +"%Y%m%d_%H%M%S")
START_EPOCH=$(date +%s)
START_TIME_UTC=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

TRIGGERED_BY=$(gcloud config get-value account 2>/dev/null || echo "unknown")

mkdir -p logs

LOG_FILE="logs/pipeline_${RUN_ID}.log"

exec > >(tee -a "$LOG_FILE") 2>&1

# ==========================================
# BIGQUERY METADATA WRITER
# ==========================================

write_run_metadata() {

    STATUS="$1"
    END_TIME_UTC="$2"
    DURATION="$3"

    bq query \
      --project_id="$PROJECT_ID" \
      --use_legacy_sql=false \
      "
MERGE \`${PROJECT_ID}.retail_metadata.pipeline_runs\` T

USING (
    SELECT
        '${RUN_ID}' AS run_id,
        '${PIPELINE_NAME}' AS pipeline_name,
        TIMESTAMP('${START_TIME_UTC}') AS start_time,
        TIMESTAMP('${END_TIME_UTC}') AS end_time,
        ${DURATION} AS duration_seconds,
        '${STATUS}' AS status,
        '${LOG_FILE}' AS log_file,
        '${PROJECT_ID}' AS project_id,
        '${ENVIRONMENT}' AS environment,
        '${TRIGGERED_BY}' AS triggered_by
) S

ON T.run_id = S.run_id

WHEN MATCHED THEN
UPDATE SET
    pipeline_name = S.pipeline_name,
    start_time = S.start_time,
    end_time = S.end_time,
    duration_seconds = S.duration_seconds,
    status = S.status,
    log_file = S.log_file,
    project_id = S.project_id,
    environment = S.environment,
    triggered_by = S.triggered_by

WHEN NOT MATCHED THEN
INSERT (
    run_id,
    pipeline_name,
    start_time,
    end_time,
    duration_seconds,
    status,
    log_file,
    project_id,
    environment,
    triggered_by
)
VALUES (
    S.run_id,
    S.pipeline_name,
    S.start_time,
    S.end_time,
    S.duration_seconds,
    S.status,
    S.log_file,
    S.project_id,
    S.environment,
    S.triggered_by
);
"
}

# ==========================================
# FAILURE HANDLER
# ==========================================

pipeline_failure() {

    EXIT_CODE=$?

    trap - ERR
    set +e

    END_EPOCH=$(date +%s)
    END_TIME_UTC=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    DURATION=$((END_EPOCH - START_EPOCH))

    echo
    echo "=========================================="
    echo "PIPELINE FAILED"
    echo "=========================================="
    echo "Run ID: $RUN_ID"
    echo "Failed at: $(date)"
    echo "Duration: ${DURATION} seconds"
    echo "Exit code: $EXIT_CODE"
    echo "Log: $LOG_FILE"

    echo
    echo "Writing FAILED run metadata to BigQuery..."

    write_run_metadata \
        "FAILED" \
        "$END_TIME_UTC" \
        "$DURATION"

    exit "$EXIT_CODE"
}

trap pipeline_failure ERR

# ==========================================
# FUNCTIONS
# ==========================================

run_sql() {

    file="$1"

    echo "Running: $file"

    bq query \
      --project_id="$PROJECT_ID" \
      --use_legacy_sql=false \
      < "$file"

    echo "SUCCESS: $file"
    echo
}

load_bronze() {

    table="$1"

    echo "Loading Bronze table: $table"

    bq load \
      --project_id="$PROJECT_ID" \
      --replace \
      --source_format=PARQUET \
      "${PROJECT_ID}:${BRONZE_DATASET}.${table}" \
      "${BUCKET}/${table}.parquet"

    echo "SUCCESS: Bronze $table"
    echo
}

# ==========================================
# PIPELINE HEADER
# ==========================================

echo "=========================================="
echo "NovaMart Retail Media Pipeline"
echo "=========================================="

echo "Run ID: $RUN_ID"
echo "Project: $PROJECT_ID"
echo "Environment: $ENVIRONMENT"
echo "Triggered by: $TRIGGERED_BY"
echo "Started at: $START_TIME_UTC"
echo "Log file: $LOG_FILE"

echo

# ==========================================
# STEP 1 - BRONZE INGESTION
# ==========================================

echo "=========================================="
echo "STEP 1 - BRONZE INGESTION"
echo "=========================================="

load_bronze customers
load_bronze products
load_bronze transactions
load_bronze web_events
load_bronze campaigns
load_bronze campaign_events

# ==========================================
# STEP 2 - SILVER TRANSFORMATIONS
# ==========================================

echo "=========================================="
echo "STEP 2 - SILVER TRANSFORMATIONS"
echo "=========================================="

run_sql sql/silver/customers.sql
run_sql sql/silver/products.sql
run_sql sql/silver/transactions.sql
run_sql sql/silver/web_events.sql
run_sql sql/silver/campaigns.sql
run_sql sql/silver/campaign_events.sql

# ==========================================
# STEP 3 - GOLD TRANSFORMATIONS
# ==========================================

echo "=========================================="
echo "STEP 3 - GOLD TRANSFORMATIONS"
echo "=========================================="

run_sql sql/gold/customer_360.sql
run_sql sql/gold/campaign_performance.sql
run_sql sql/gold/category_performance.sql
run_sql sql/gold/audience_features.sql
run_sql sql/gold/funnel_performance.sql
run_sql sql/gold/product_performance.sql

# ==========================================
# STEP 4 - PIPELINE VALIDATION
# ==========================================

echo "=========================================="
echo "STEP 4 - PIPELINE VALIDATION"
echo "=========================================="

bq query \
  --project_id="$PROJECT_ID" \
  --use_legacy_sql=false \
  '
SELECT
    "bronze_customers" AS table_name,
    COUNT(*) AS row_count
FROM `novamart-retail-media.retail_bronze.customers`

UNION ALL

SELECT
    "bronze_products",
    COUNT(*)
FROM `novamart-retail-media.retail_bronze.products`

UNION ALL

SELECT
    "bronze_transactions",
    COUNT(*)
FROM `novamart-retail-media.retail_bronze.transactions`

UNION ALL

SELECT
    "bronze_web_events",
    COUNT(*)
FROM `novamart-retail-media.retail_bronze.web_events`

UNION ALL

SELECT
    "bronze_campaigns",
    COUNT(*)
FROM `novamart-retail-media.retail_bronze.campaigns`

UNION ALL

SELECT
    "bronze_campaign_events",
    COUNT(*)
FROM `novamart-retail-media.retail_bronze.campaign_events`

UNION ALL

SELECT
    "silver_customers",
    COUNT(*)
FROM `novamart-retail-media.retail_silver.customers`

UNION ALL

SELECT
    "silver_products",
    COUNT(*)
FROM `novamart-retail-media.retail_silver.products`

UNION ALL

SELECT
    "silver_transactions",
    COUNT(*)
FROM `novamart-retail-media.retail_silver.transactions`

UNION ALL

SELECT
    "silver_web_events",
    COUNT(*)
FROM `novamart-retail-media.retail_silver.web_events`

UNION ALL

SELECT
    "silver_campaigns",
    COUNT(*)
FROM `novamart-retail-media.retail_silver.campaigns`

UNION ALL

SELECT
    "silver_campaign_events",
    COUNT(*)
FROM `novamart-retail-media.retail_silver.campaign_events`

UNION ALL

SELECT
    "gold_customer_360",
    COUNT(*)
FROM `novamart-retail-media.retail_gold.customer_360`

UNION ALL

SELECT
    "gold_campaign_performance",
    COUNT(*)
FROM `novamart-retail-media.retail_gold.campaign_performance`

UNION ALL

SELECT
    "gold_category_performance",
    COUNT(*)
FROM `novamart-retail-media.retail_gold.category_performance`

UNION ALL

SELECT
    "gold_audience_features",
    COUNT(*)
FROM `novamart-retail-media.retail_gold.audience_features`

UNION ALL

SELECT
    "gold_funnel_performance",
    COUNT(*)
FROM `novamart-retail-media.retail_gold.funnel_performance`

UNION ALL

SELECT
    "gold_product_performance",
    COUNT(*)
FROM `novamart-retail-media.retail_gold.product_performance`

ORDER BY table_name;
'

# ==========================================
# STEP 5 - DATA QUALITY VALIDATION
# ==========================================

echo
echo "=========================================="
echo "STEP 5 - DATA QUALITY VALIDATION"
echo "=========================================="

./scripts/run_data_quality.sh

echo
echo "SUCCESS: Data quality validation passed."

# ==========================================
# STEP 6 - ANALYTICS / BI VIEWS
# ==========================================

echo
echo "=========================================="
echo "STEP 6 - ANALYTICS / BI VIEWS"
echo "=========================================="

run_sql "sql/analytics/executive_kpis.sql"
run_sql "sql/analytics/channel_performance.sql"
run_sql "sql/analytics/audience_insights.sql"
run_sql "sql/analytics/product_category_performance.sql"
run_sql "sql/analytics/product_insights.sql"

echo
echo "SUCCESS: Analytics / BI views refreshed."

# ==========================================
# WRITE SUCCESS METADATA
# ==========================================

END_EPOCH=$(date +%s)
END_TIME_UTC=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
DURATION=$((END_EPOCH - START_EPOCH))

echo
echo "Writing SUCCESS run metadata to BigQuery..."

write_run_metadata \
    "SUCCESS" \
    "$END_TIME_UTC" \
    "$DURATION"

# ==========================================
# PIPELINE SUCCESS
# ==========================================

echo
echo "=========================================="
echo "PIPELINE COMPLETED SUCCESSFULLY"
echo "=========================================="

echo "Run ID: $RUN_ID"
echo "Completed at: $(date)"
echo "Duration: ${DURATION} seconds"
echo "Status: SUCCESS"
echo "Log saved to: $LOG_FILE"
echo "Metadata table: ${PROJECT_ID}.retail_metadata.pipeline_runs"
