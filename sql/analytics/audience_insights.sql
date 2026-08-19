CREATE OR REPLACE VIEW `novamart-retail-media.retail_gold.vw_audience_insights` AS

SELECT
    audience_segment,

    COUNT(*) AS customers,

    ROUND(AVG(total_spend), 2) AS avg_total_spend,
    ROUND(SUM(total_spend), 2) AS total_spend,

    ROUND(AVG(total_profit), 2) AS avg_total_profit,

    ROUND(AVG(total_transactions), 2) AS avg_transactions,
    ROUND(AVG(avg_order_value), 2) AS avg_order_value,

    ROUND(AVG(total_web_events), 2) AS avg_web_events,
    ROUND(AVG(product_views), 2) AS avg_product_views,

    ROUND(AVG(avg_intent_score), 2) AS avg_intent_score,

    SUM(campaign_impressions) AS campaign_impressions,
    SUM(campaign_clicks) AS campaign_clicks,
    SUM(campaign_conversions) AS campaign_conversions,

    ROUND(
        SAFE_DIVIDE(
            SUM(campaign_clicks),
            SUM(campaign_impressions)
        ) * 100,
        2
    ) AS ctr_pct,

    ROUND(
        SAFE_DIVIDE(
            SUM(campaign_conversions),
            SUM(campaign_clicks)
        ) * 100,
        2
    ) AS conversion_rate_pct,

    ROUND(
        SAFE_DIVIDE(
            COUNT(*),
            SUM(COUNT(*)) OVER ()
        ) * 100,
        2
    ) AS customer_share_pct

FROM `novamart-retail-media.retail_gold.audience_features`

GROUP BY audience_segment;
