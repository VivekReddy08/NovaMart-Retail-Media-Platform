CREATE OR REPLACE TABLE `novamart-retail-media.retail_silver.customers` AS

SELECT
    customer_id,
    TRIM(first_name) AS first_name,
    TRIM(last_name) AS last_name,
    LOWER(TRIM(email)) AS email,

    CAST(age AS INT64) AS age,

    TRIM(city) AS city,
    UPPER(TRIM(state)) AS state,
    TRIM(loyalty_tier) AS loyalty_tier,
    TRIM(preferred_channel) AS preferred_channel,
    TRIM(favorite_category) AS favorite_category,

    CAST(engagement_level AS FLOAT64) AS engagement_level,
    CAST(discount_sensitivity AS FLOAT64) AS discount_sensitivity,

    CAST(electronics_affinity AS FLOAT64) AS electronics_affinity,
    CAST(sports_fitness_affinity AS FLOAT64) AS sports_fitness_affinity,
    CAST(fashion_affinity AS FLOAT64) AS fashion_affinity,
    CAST(beauty_affinity AS FLOAT64) AS beauty_affinity,
    CAST(home_kitchen_affinity AS FLOAT64) AS home_kitchen_affinity,
    CAST(grocery_affinity AS FLOAT64) AS grocery_affinity,
    CAST(pet_supplies_affinity AS FLOAT64) AS pet_supplies_affinity,

    CASE
        WHEN age BETWEEN 18 AND 24 THEN "18-24"
        WHEN age BETWEEN 25 AND 34 THEN "25-34"
        WHEN age BETWEEN 35 AND 44 THEN "35-44"
        WHEN age BETWEEN 45 AND 54 THEN "45-54"
        WHEN age >= 55 THEN "55+"
        ELSE "Unknown"
    END AS age_group,

    CURRENT_TIMESTAMP() AS processed_at

FROM `novamart-retail-media.retail_bronze.customers`

WHERE customer_id IS NOT NULL

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY customer_id
    ORDER BY customer_id
) = 1;
