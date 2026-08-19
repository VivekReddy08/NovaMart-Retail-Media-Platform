CREATE OR REPLACE VIEW `novamart-retail-media.retail_gold.vw_channel_performance` AS

SELECT
    channel,

    COUNT(*) AS campaigns,

    ROUND(SUM(budget), 2) AS total_budget,
    ROUND(SUM(attributed_revenue), 2) AS attributed_revenue,

    SUM(impressions) AS impressions,
    SUM(clicks) AS clicks,
    SUM(conversions) AS conversions,

    ROUND(
        SAFE_DIVIDE(SUM(clicks), SUM(impressions)) * 100,
        2
    ) AS ctr_pct,

    ROUND(
        SAFE_DIVIDE(SUM(conversions), SUM(clicks)) * 100,
        2
    ) AS conversion_rate_pct,

    ROUND(
        SAFE_DIVIDE(SUM(attributed_revenue), SUM(budget)),
        2
    ) AS roas,

    ROUND(
        SAFE_DIVIDE(SUM(budget), SUM(clicks)),
        2
    ) AS cost_per_click,

    ROUND(
        SAFE_DIVIDE(SUM(budget), SUM(conversions)),
        2
    ) AS cost_per_conversion,

    SUM(unique_customers_reached) AS customers_reached

FROM `novamart-retail-media.retail_gold.campaign_performance`

GROUP BY channel;
