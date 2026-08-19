CREATE OR REPLACE TABLE `novamart-retail-media.retail_silver.campaigns` AS

SELECT
    campaign_id,
    TRIM(campaign_name) AS campaign_name,
    TRIM(campaign_type) AS campaign_type,
    TRIM(target_category) AS target_category,
    TRIM(channel) AS channel,

    CAST(start_date AS DATE) AS start_date,
    CAST(end_date AS DATE) AS end_date,

    DATE_DIFF(
        CAST(end_date AS DATE),
        CAST(start_date AS DATE),
        DAY
    ) + 1 AS campaign_duration_days,

    CAST(budget AS NUMERIC) AS budget,

    SAFE_DIVIDE(
        CAST(budget AS NUMERIC),
        DATE_DIFF(
            CAST(end_date AS DATE),
            CAST(start_date AS DATE),
            DAY
        ) + 1
    ) AS daily_budget,

    TRIM(status) AS status,

    CASE
        WHEN budget < 30000 THEN "Small"
        WHEN budget < 75000 THEN "Medium"
        WHEN budget < 125000 THEN "Large"
        ELSE "Enterprise"
    END AS budget_tier,

    CURRENT_TIMESTAMP() AS processed_at

FROM `novamart-retail-media.retail_bronze.campaigns`

WHERE
    campaign_id IS NOT NULL
    AND budget > 0
    AND end_date >= start_date

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY campaign_id
    ORDER BY end_date DESC
) = 1;
