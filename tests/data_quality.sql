-- ============================================
-- NovaMart Retail Media - Data Quality Checks
-- ============================================

-- 1. Bronze row-count sanity
SELECT
    'bronze_customers' AS check_name,
    COUNT(*) AS actual_value,
    1000 AS expected_value,
    COUNT(*) = 1000 AS passed
FROM `novamart-retail-media.retail_bronze.customers`

UNION ALL

SELECT
    'bronze_products',
    COUNT(*),
    500,
    COUNT(*) = 500
FROM `novamart-retail-media.retail_bronze.products`

UNION ALL

SELECT
    'bronze_transactions',
    COUNT(*),
    5000,
    COUNT(*) = 5000
FROM `novamart-retail-media.retail_bronze.transactions`

UNION ALL

SELECT
    'bronze_web_events',
    COUNT(*),
    15000,
    COUNT(*) = 15000
FROM `novamart-retail-media.retail_bronze.web_events`

UNION ALL

SELECT
    'bronze_campaigns',
    COUNT(*),
    20,
    COUNT(*) = 20
FROM `novamart-retail-media.retail_bronze.campaigns`

UNION ALL

SELECT
    'bronze_campaign_events',
    COUNT(*),
    25000,
    COUNT(*) = 25000
FROM `novamart-retail-media.retail_bronze.campaign_events`

UNION ALL

-- 2. Silver primary-key checks
SELECT
    'silver_customers_unique_ids',
    COUNT(DISTINCT customer_id),
    COUNT(*),
    COUNT(DISTINCT customer_id) = COUNT(*)
FROM `novamart-retail-media.retail_silver.customers`

UNION ALL

SELECT
    'silver_products_unique_ids',
    COUNT(DISTINCT product_id),
    COUNT(*),
    COUNT(DISTINCT product_id) = COUNT(*)
FROM `novamart-retail-media.retail_silver.products`

UNION ALL

SELECT
    'silver_transactions_unique_ids',
    COUNT(DISTINCT transaction_id),
    COUNT(*),
    COUNT(DISTINCT transaction_id) = COUNT(*)
FROM `novamart-retail-media.retail_silver.transactions`

UNION ALL

SELECT
    'silver_web_events_unique_ids',
    COUNT(DISTINCT event_id),
    COUNT(*),
    COUNT(DISTINCT event_id) = COUNT(*)
FROM `novamart-retail-media.retail_silver.web_events`

UNION ALL

SELECT
    'silver_campaigns_unique_ids',
    COUNT(DISTINCT campaign_id),
    COUNT(*),
    COUNT(DISTINCT campaign_id) = COUNT(*)
FROM `novamart-retail-media.retail_silver.campaigns`

UNION ALL

SELECT
    'silver_campaign_events_unique_ids',
    COUNT(DISTINCT campaign_event_id),
    COUNT(*),
    COUNT(DISTINCT campaign_event_id) = COUNT(*)
FROM `novamart-retail-media.retail_silver.campaign_events`

UNION ALL

-- 3. Null key checks
SELECT
    'silver_customer_null_keys',
    COUNTIF(customer_id IS NULL),
    0,
    COUNTIF(customer_id IS NULL) = 0
FROM `novamart-retail-media.retail_silver.customers`

UNION ALL

SELECT
    'silver_product_null_keys',
    COUNTIF(product_id IS NULL),
    0,
    COUNTIF(product_id IS NULL) = 0
FROM `novamart-retail-media.retail_silver.products`

UNION ALL

SELECT
    'silver_transaction_null_keys',
    COUNTIF(transaction_id IS NULL),
    0,
    COUNTIF(transaction_id IS NULL) = 0
FROM `novamart-retail-media.retail_silver.transactions`

UNION ALL

-- 4. Financial/business-rule checks
SELECT
    'transaction_negative_net_amount',
    COUNTIF(net_amount < 0),
    0,
    COUNTIF(net_amount < 0) = 0
FROM `novamart-retail-media.retail_silver.transactions`

UNION ALL

SELECT
    'transaction_invalid_profit_math',
    COUNTIF(ABS(net_amount - total_cost - profit) > 0.01),
    0,
    COUNTIF(ABS(net_amount - total_cost - profit) > 0.01) = 0
FROM `novamart-retail-media.retail_silver.transactions`

UNION ALL

SELECT
    'product_cost_above_price',
    COUNTIF(unit_cost > unit_price),
    0,
    COUNTIF(unit_cost > unit_price) = 0
FROM `novamart-retail-media.retail_silver.products`

UNION ALL

SELECT
    'campaign_nonpositive_budget',
    COUNTIF(budget <= 0),
    0,
    COUNTIF(budget <= 0) = 0
FROM `novamart-retail-media.retail_silver.campaigns`

UNION ALL

SELECT
    'campaign_invalid_date_range',
    COUNTIF(end_date < start_date),
    0,
    COUNTIF(end_date < start_date) = 0
FROM `novamart-retail-media.retail_silver.campaigns`

UNION ALL

-- 5. Gold sanity checks
SELECT
    'gold_customer_360_rows',
    COUNT(*),
    1000,
    COUNT(*) = 1000
FROM `novamart-retail-media.retail_gold.customer_360`

UNION ALL

SELECT
    'gold_audience_features_rows',
    COUNT(*),
    1000,
    COUNT(*) = 1000
FROM `novamart-retail-media.retail_gold.audience_features`

UNION ALL

SELECT
    'gold_product_performance_rows',
    COUNT(*),
    500,
    COUNT(*) = 500
FROM `novamart-retail-media.retail_gold.product_performance`

UNION ALL

SELECT
    'gold_campaign_performance_rows',
    COUNT(*),
    20,
    COUNT(*) = 20
FROM `novamart-retail-media.retail_gold.campaign_performance`

UNION ALL

SELECT
    'gold_category_performance_rows',
    COUNT(*),
    7,
    COUNT(*) = 7
FROM `novamart-retail-media.retail_gold.category_performance`

UNION ALL

SELECT
    'gold_funnel_nonnegative_counts',
    COUNTIF(
        product_views < 0
        OR add_to_cart < 0
        OR checkouts < 0
        OR purchases < 0
    ),
    0,
    COUNTIF(
        product_views < 0
        OR add_to_cart < 0
        OR checkouts < 0
        OR purchases < 0
    ) = 0
FROM `novamart-retail-media.retail_gold.funnel_performance`;
