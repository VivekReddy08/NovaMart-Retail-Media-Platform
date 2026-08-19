CREATE OR REPLACE VIEW `novamart-retail-media.retail_gold.vw_product_category_performance` AS

SELECT
    category,

    COUNT(*) AS products,

    SUM(transaction_count) AS transactions,
    SUM(units_sold) AS units_sold,

    ROUND(SUM(revenue), 2) AS revenue,
    ROUND(SUM(profit), 2) AS profit,

    ROUND(
        SAFE_DIVIDE(SUM(profit), SUM(revenue)) * 100,
        2
    ) AS profit_margin_pct,

    SUM(purchasing_customers) AS purchasing_customers,

    SUM(web_events) AS web_events,
    SUM(product_views) AS product_views,
    SUM(searches) AS searches,
    SUM(wishlist_events) AS wishlist_events,
    SUM(add_to_cart_events) AS add_to_cart_events,
    SUM(checkout_events) AS checkout_events,
    SUM(web_purchase_events) AS web_purchases,

    ROUND(
        SAFE_DIVIDE(
            SUM(add_to_cart_events),
            SUM(product_views)
        ) * 100,
        2
    ) AS view_to_cart_pct,

    ROUND(
        SAFE_DIVIDE(
            SUM(checkout_events),
            SUM(add_to_cart_events)
        ) * 100,
        2
    ) AS cart_to_checkout_pct,

    ROUND(
        SAFE_DIVIDE(
            SUM(web_purchase_events),
            SUM(checkout_events)
        ) * 100,
        2
    ) AS checkout_to_purchase_pct,

    ROUND(
        SAFE_DIVIDE(
            SUM(web_purchase_events),
            SUM(product_views)
        ) * 100,
        2
    ) AS overall_web_conversion_pct

FROM `novamart-retail-media.retail_gold.product_performance`

GROUP BY category;
