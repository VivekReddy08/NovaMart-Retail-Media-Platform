CREATE OR REPLACE TABLE `novamart-retail-media.retail_silver.campaign_events`
PARTITION BY event_date
CLUSTER BY campaign_id, customer_id, product_id, event_type
AS

SELECT
    campaign_event_id,
    campaign_id,
    customer_id,
    product_id,

    TRIM(event_type) AS event_type,

    CAST(event_timestamp AS TIMESTAMP) AS event_timestamp,
    DATE(event_timestamp) AS event_date,

    EXTRACT(YEAR FROM event_timestamp) AS event_year,
    EXTRACT(MONTH FROM event_timestamp) AS event_month,
    EXTRACT(DAYOFWEEK FROM event_timestamp) AS event_day_of_week,
    EXTRACT(HOUR FROM event_timestamp) AS event_hour,

    TRIM(channel) AS channel,
    TRIM(target_category) AS target_category,

    CAST(revenue AS NUMERIC) AS revenue,

    CASE
        WHEN event_type = "impression" THEN 1
        ELSE 0
    END AS impression_flag,

    CASE
        WHEN event_type = "click" THEN 1
        ELSE 0
    END AS click_flag,

    CASE
        WHEN event_type = "conversion" THEN 1
        ELSE 0
    END AS conversion_flag,

    CASE
        WHEN event_type = "conversion" AND revenue > 0
        THEN CAST(revenue AS NUMERIC)
        ELSE 0
    END AS attributed_revenue,

    CURRENT_TIMESTAMP() AS processed_at

FROM `novamart-retail-media.retail_bronze.campaign_events`

WHERE
    campaign_event_id IS NOT NULL
    AND campaign_id IS NOT NULL
    AND customer_id IS NOT NULL
    AND product_id IS NOT NULL
    AND event_timestamp IS NOT NULL
    AND revenue >= 0

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY campaign_event_id
    ORDER BY event_timestamp DESC
) = 1;
