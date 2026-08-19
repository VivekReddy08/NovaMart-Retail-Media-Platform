CREATE OR REPLACE TABLE `novamart-retail-media.retail_silver.products` AS

SELECT
    product_id,
    TRIM(product_name) AS product_name,
    TRIM(category) AS category,
    TRIM(subcategory) AS subcategory,
    TRIM(brand) AS brand,

    CAST(unit_price AS NUMERIC) AS unit_price,
    CAST(unit_cost AS NUMERIC) AS unit_cost,

    CAST(unit_price - unit_cost AS NUMERIC) AS unit_margin,

    SAFE_DIVIDE(
        unit_price - unit_cost,
        unit_price
    ) AS margin_pct,

    CAST(launch_date AS DATE) AS launch_date,
    CAST(is_active AS BOOL) AS is_active,

    CASE
        WHEN unit_price < 25 THEN "Budget"
        WHEN unit_price < 100 THEN "Value"
        WHEN unit_price < 500 THEN "Premium"
        ELSE "Luxury"
    END AS price_tier,

    CURRENT_TIMESTAMP() AS silver_processed_at

FROM `novamart-retail-media.retail_bronze.products`

WHERE
    product_id IS NOT NULL
    AND unit_price > 0
    AND unit_cost >= 0
    AND unit_cost <= unit_price

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY product_id
    ORDER BY product_id
) = 1;
