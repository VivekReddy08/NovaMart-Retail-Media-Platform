CREATE OR REPLACE TABLE `novamart-retail-media.retail_gold.campaign_performance` AS

SELECT
    c.campaign_id,
    c.campaign_name,
    c.campaign_type,
    c.target_category,
    c.channel,
    c.start_date,
    c.end_date,
    c.budget,
    c.status,

    COUNT(ce.campaign_event_id) AS total_events,

    COALESCE(SUM(ce.impression_flag), 0) AS impressions,
    COALESCE(SUM(ce.click_flag), 0) AS clicks,
    COALESCE(SUM(ce.conversion_flag), 0) AS conversions,

    ROUND(
        SAFE_DIVIDE(
            SUM(ce.click_flag),
            SUM(ce.impression_flag)
        ) * 100,
        2
    ) AS ctr_pct,

    ROUND(
        SAFE_DIVIDE(
            SUM(ce.conversion_flag),
            SUM(ce.click_flag)
        ) * 100,
        2
    ) AS conversion_rate_pct,

    ROUND(
        COALESCE(SUM(ce.attributed_revenue), 0),
        2
    ) AS attributed_revenue,

    ROUND(
        SAFE_DIVIDE(
            SUM(ce.attributed_revenue),
            c.budget
        ),
        2
    ) AS roas,

    ROUND(
        SAFE_DIVIDE(
            c.budget,
            SUM(ce.click_flag)
        ),
        2
    ) AS cost_per_click,

    ROUND(
        SAFE_DIVIDE(
            c.budget,
            SUM(ce.conversion_flag)
        ),
        2
    ) AS cost_per_conversion,

    COUNT(
        DISTINCT CASE
            WHEN ce.impression_flag = 1
            THEN ce.customer_id
        END
    ) AS unique_customers_reached,

    CURRENT_TIMESTAMP() AS gold_processed_at

FROM `novamart-retail-media.retail_silver.campaigns` c

LEFT JOIN `novamart-retail-media.retail_silver.campaign_events` ce
    ON c.campaign_id = ce.campaign_id

GROUP BY
    c.campaign_id,
    c.campaign_name,
    c.campaign_type,
    c.target_category,
    c.channel,
    c.start_date,
    c.end_date,
    c.budget,
    c.status;
