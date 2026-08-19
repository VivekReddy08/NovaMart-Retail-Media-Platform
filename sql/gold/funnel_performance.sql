CREATE OR REPLACE TABLE `novamart-retail-media.retail_gold.funnel_performance` AS

SELECT
    category,
    traffic_source,
    device_type,

    COUNT(*) AS total_events,

    COUNTIF(event_type = 'product_view') AS product_views,
    COUNTIF(event_type = 'add_to_cart') AS add_to_cart,
    COUNTIF(event_type = 'checkout') AS checkouts,
    COUNTIF(event_type = 'purchase') AS purchases,

    COUNT(DISTINCT customer_id) AS unique_customers,

    ROUND(
        SAFE_DIVIDE(
            COUNTIF(event_type = 'add_to_cart'),
            COUNTIF(event_type = 'product_view')
        ) * 100,
        2
    ) AS view_to_cart_pct,

    ROUND(
        SAFE_DIVIDE(
            COUNTIF(event_type = 'checkout'),
            COUNTIF(event_type = 'add_to_cart')
        ) * 100,
        2
    ) AS cart_to_checkout_pct,

    ROUND(
        SAFE_DIVIDE(
            COUNTIF(event_type = 'purchase'),
            COUNTIF(event_type = 'checkout')
        ) * 100,
        2
    ) AS checkout_to_purchase_pct,

    ROUND(
        SAFE_DIVIDE(
            COUNTIF(event_type = 'purchase'),
            COUNTIF(event_type = 'product_view')
        ) * 100,
        2
    ) AS overall_conversion_pct,

    ROUND(AVG(intent_score), 2) AS avg_intent_score,

    CURRENT_TIMESTAMP() AS gold_processed_at

FROM `novamart-retail-media.retail_silver.web_events`

GROUP BY
    category,
    traffic_source,
    device_type;
