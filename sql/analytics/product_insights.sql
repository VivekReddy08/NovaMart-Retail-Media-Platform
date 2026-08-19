CREATE OR REPLACE VIEW `novamart-retail-media.retail_gold.vw_product_insights` AS

SELECT
    product_id,
    product_name,
    category,
    subcategory,
    brand,

    unit_price,
    unit_cost,

    transaction_count AS transactions,
    units_sold,
    revenue,
    profit,

    ROUND(
        SAFE_DIVIDE(profit, revenue) * 100,
        2
    ) AS profit_margin_pct,

    purchasing_customers,

    product_views,
    searches,
    wishlist_events,
    add_to_cart_events,
    checkout_events,
    web_purchase_events AS web_purchases,

    ROUND(
        SAFE_DIVIDE(add_to_cart_events, product_views) * 100,
        2
    ) AS view_to_cart_pct,

    ROUND(
        SAFE_DIVIDE(checkout_events, add_to_cart_events) * 100,
        2
    ) AS cart_to_checkout_pct,

    ROUND(
        SAFE_DIVIDE(web_purchase_events, checkout_events) * 100,
        2
    ) AS checkout_to_purchase_pct,

    ROUND(
        SAFE_DIVIDE(web_purchase_events, product_views) * 100,
        2
    ) AS overall_web_conversion_pct

FROM `novamart-retail-media.retail_gold.product_performance`;
