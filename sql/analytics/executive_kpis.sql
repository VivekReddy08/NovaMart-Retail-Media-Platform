CREATE OR REPLACE VIEW `novamart-retail-media.retail_gold.vw_executive_kpis` AS

WITH sales AS (
    SELECT
        SUM(revenue) AS total_revenue,
        SUM(profit) AS total_profit,
        SUM(units_sold) AS total_units_sold,
        SUM(transaction_count) AS total_transactions
    FROM `novamart-retail-media.retail_gold.product_performance`
),

customers AS (
    SELECT
        COUNT(*) AS total_customers,
        COUNTIF(customer_segment = "High Value") AS high_value_customers,
        COUNTIF(customer_segment = "High Intent") AS high_intent_customers,
        COUNTIF(customer_segment = "At Risk") AS at_risk_customers
    FROM `novamart-retail-media.retail_gold.customer_360`
),

campaigns AS (
    SELECT
        SUM(attributed_revenue) AS campaign_attributed_revenue,
        SUM(impressions) AS total_impressions,
        SUM(clicks) AS total_clicks,
        SUM(conversions) AS total_conversions,
        ROUND(SAFE_DIVIDE(SUM(clicks), SUM(impressions)) * 100, 2) AS overall_ctr_pct,
        ROUND(SAFE_DIVIDE(SUM(conversions), SUM(clicks)) * 100, 2) AS overall_conversion_rate_pct,
        ROUND(SAFE_DIVIDE(SUM(attributed_revenue), SUM(budget)), 2) AS overall_roas
    FROM `novamart-retail-media.retail_gold.campaign_performance`
),

funnel AS (
    SELECT
        SUM(product_views) AS product_views,
        SUM(add_to_cart) AS add_to_cart,
        SUM(checkouts) AS checkouts,
        SUM(purchases) AS purchases,
        ROUND(SAFE_DIVIDE(SUM(purchases), SUM(product_views)) * 100, 2) AS overall_web_conversion_pct
    FROM `novamart-retail-media.retail_gold.funnel_performance`
)

SELECT
    CURRENT_TIMESTAMP() AS refreshed_at,

    ROUND(s.total_revenue, 2) AS total_revenue,
    ROUND(s.total_profit, 2) AS total_profit,
    s.total_units_sold,
    s.total_transactions,

    c.total_customers,
    c.high_value_customers,
    c.high_intent_customers,
    c.at_risk_customers,

    ROUND(ca.campaign_attributed_revenue, 2) AS campaign_attributed_revenue,
    ca.total_impressions,
    ca.total_clicks,
    ca.total_conversions,
    ca.overall_ctr_pct,
    ca.overall_conversion_rate_pct,
    ca.overall_roas,

    f.product_views,
    f.add_to_cart,
    f.checkouts,
    f.purchases,
    f.overall_web_conversion_pct

FROM sales s
CROSS JOIN customers c
CROSS JOIN campaigns ca
CROSS JOIN funnel f;
