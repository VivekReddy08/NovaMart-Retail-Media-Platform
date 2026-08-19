CREATE OR REPLACE TABLE `novamart-retail-media.retail_gold.product_performance` AS

WITH sales_metrics AS (
    SELECT
        product_id,
        COUNT(*) AS transaction_count,
        SUM(quantity) AS units_sold,
        ROUND(SUM(net_amount), 2) AS revenue,
        ROUND(SUM(profit), 2) AS profit,
        COUNT(DISTINCT customer_id) AS purchasing_customers
    FROM `novamart-retail-media.retail_silver.transactions`
    GROUP BY product_id
),

web_metrics AS (
    SELECT
        product_id,
        COUNT(*) AS web_events,
        COUNTIF(event_type = 'product_view') AS product_views,
        COUNTIF(event_type = 'search') AS searches,
        COUNTIF(event_type = 'wishlist') AS wishlist_events,
        COUNTIF(event_type = 'add_to_cart') AS add_to_cart_events,
        COUNTIF(event_type = 'checkout') AS checkout_events,
        COUNTIF(event_type = 'purchase') AS web_purchase_events,
        COUNT(DISTINCT customer_id) AS engaged_customers
    FROM `novamart-retail-media.retail_silver.web_events`
    WHERE product_id IS NOT NULL
    GROUP BY product_id
)

SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.subcategory,
    p.brand,
    p.unit_price,
    p.unit_cost,

    COALESCE(s.transaction_count, 0) AS transaction_count,
    COALESCE(s.units_sold, 0) AS units_sold,
    COALESCE(s.revenue, 0) AS revenue,
    COALESCE(s.profit, 0) AS profit,
    COALESCE(s.purchasing_customers, 0) AS purchasing_customers,

    COALESCE(w.web_events, 0) AS web_events,
    COALESCE(w.product_views, 0) AS product_views,
    COALESCE(w.searches, 0) AS searches,
    COALESCE(w.wishlist_events, 0) AS wishlist_events,
    COALESCE(w.add_to_cart_events, 0) AS add_to_cart_events,
    COALESCE(w.checkout_events, 0) AS checkout_events,
    COALESCE(w.web_purchase_events, 0) AS web_purchase_events,
    COALESCE(w.engaged_customers, 0) AS engaged_customers,

    ROUND(
        SAFE_DIVIDE(
            COALESCE(s.profit, 0),
            COALESCE(s.revenue, 0)
        ) * 100,
        2
    ) AS profit_margin_pct,

    ROUND(
        SAFE_DIVIDE(
            COALESCE(w.add_to_cart_events, 0),
            COALESCE(w.product_views, 0)
        ) * 100,
        2
    ) AS view_to_cart_rate_pct,

    ROUND(
        SAFE_DIVIDE(
            COALESCE(w.web_purchase_events, 0),
            COALESCE(w.product_views, 0)
        ) * 100,
        2
    ) AS view_to_purchase_rate_pct,

    CURRENT_TIMESTAMP() AS gold_processed_at

FROM `novamart-retail-media.retail_silver.products` p

LEFT JOIN sales_metrics s
    ON p.product_id = s.product_id

LEFT JOIN web_metrics w
    ON p.product_id = w.product_id;
