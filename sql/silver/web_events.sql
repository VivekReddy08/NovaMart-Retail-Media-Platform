CREATE OR REPLACE TABLE `novamart-retail-media.retail_silver.web_events`
PARTITION BY event_date
CLUSTER BY customer_id, product_id, event_type, category
AS

SELECT
    event_id,
    customer_id,
    session_id,
    product_id,

    TRIM(event_type) AS event_type,

    CAST(event_timestamp AS TIMESTAMP) AS event_timestamp,
    DATE(event_timestamp) AS event_date,

    EXTRACT(YEAR FROM event_timestamp) AS event_year,
    EXTRACT(MONTH FROM event_timestamp) AS event_month,
    EXTRACT(DAYOFWEEK FROM event_timestamp) AS event_day_of_week,
    EXTRACT(HOUR FROM event_timestamp) AS event_hour,

    TRIM(device_type) AS device_type,
    TRIM(traffic_source) AS traffic_source,

    TRIM(category) AS category,
    TRIM(subcategory) AS subcategory,
    TRIM(brand) AS brand,

    CASE
        WHEN event_type = "purchase" THEN 5
        WHEN event_type = "checkout" THEN 4
        WHEN event_type = "add_to_cart" THEN 3
        WHEN event_type = "wishlist" THEN 2
        WHEN event_type = "product_view" THEN 2
        WHEN event_type = "search" THEN 1
        WHEN event_type = "page_view" THEN 1
        WHEN event_type = "remove_from_cart" THEN 0
        ELSE 0
    END AS intent_score,

    CASE
        WHEN event_type IN ("purchase", "checkout") THEN "High"
        WHEN event_type IN ("add_to_cart", "wishlist", "product_view") THEN "Medium"
        ELSE "Low"
    END AS intent_level,

    CURRENT_TIMESTAMP() AS processed_at

FROM `novamart-retail-media.retail_bronze.web_events`

WHERE
    event_id IS NOT NULL
    AND customer_id IS NOT NULL
    AND product_id IS NOT NULL
    AND event_timestamp IS NOT NULL

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY event_id
    ORDER BY event_timestamp DESC
) = 1;
