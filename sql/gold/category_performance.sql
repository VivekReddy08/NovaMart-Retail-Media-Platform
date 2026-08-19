CREATE OR REPLACE TABLE `novamart-retail-media.retail_gold.category_performance` AS

WITH product_metrics AS (
    SELECT
        category,
        COUNT(DISTINCT product_id) AS total_products,
        ROUND(AVG(unit_price), 2) AS avg_product_price,
        ROUND(AVG(unit_margin), 2) AS avg_unit_margin,
        ROUND(AVG(margin_pct) * 100, 2) AS avg_margin_pct
    FROM `novamart-retail-media.retail_silver.products`
    GROUP BY category
),

sales_metrics AS (
    SELECT
        category,
        COUNT(*) AS transaction_count,
        SUM(quantity) AS units_sold,
        ROUND(SUM(net_amount), 2) AS revenue,
        ROUND(SUM(profit), 2) AS profit,
        COUNT(DISTINCT customer_id) AS purchasing_customers,
        ROUND(AVG(net_amount), 2) AS avg_order_value
    FROM `novamart-retail-media.retail_silver.transactions`
    GROUP BY category
),

web_metrics AS (
    SELECT
        category,
        COUNT(*) AS total_web_events,
        COUNTIF(event_type = "product_view") AS product_views,
        COUNTIF(event_type = "search") AS searches,
        COUNTIF(event_type = "wishlist") AS wishlist_events,
        COUNTIF(event_type = "add_to_cart") AS add_to_cart_events,
        COUNTIF(event_type = "checkout") AS checkout_events,
        COUNTIF(event_type = "purchase") AS web_purchase_events,
        COUNT(DISTINCT customer_id) AS engaged_customers,
        ROUND(AVG(intent_score), 2) AS avg_intent_score
    FROM `novamart-retail-media.retail_silver.web_events`
    GROUP BY category
)

SELECT
    p.category,

    p.total_products,
    p.avg_product_price,
    p.avg_unit_margin,
    p.avg_margin_pct,

    COALESCE(s.transaction_count, 0) AS transaction_count,
    COALESCE(s.units_sold, 0) AS units_sold,
    COALESCE(s.revenue, 0) AS revenue,
    COALESCE(s.profit, 0) AS profit,
    COALESCE(s.purchasing_customers, 0) AS purchasing_customers,
    COALESCE(s.avg_order_value, 0) AS avg_order_value,

    COALESCE(w.total_web_events, 0) AS total_web_events,
    COALESCE(w.product_views, 0) AS product_views,
    COALESCE(w.searches, 0) AS searches,
    COALESCE(w.wishlist_events, 0) AS wishlist_events,
    COALESCE(w.add_to_cart_events, 0) AS add_to_cart_events,
    COALESCE(w.checkout_events, 0) AS checkout_events,
    COALESCE(w.web_purchase_events, 0) AS web_purchase_events,
    COALESCE(w.engaged_customers, 0) AS engaged_customers,
    COALESCE(w.avg_intent_score, 0) AS avg_intent_score,

    ROUND(
        SAFE_DIVIDE(
            COALESCE(s.profit, 0),
            COALESCE(s.revenue, 0)
        ) * 100,
        2
    ) AS realized_profit_margin_pct,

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

FROM product_metrics p

LEFT JOIN sales_metrics s
    ON p.category = s.category

LEFT JOIN web_metrics w
    ON p.category = w.category;
