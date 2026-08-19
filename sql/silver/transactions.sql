CREATE OR REPLACE TABLE `novamart-retail-media.retail_silver.transactions`
PARTITION BY transaction_date
CLUSTER BY customer_id, product_id, category
AS

SELECT
    transaction_id,
    customer_id,
    product_id,

    CAST(transaction_timestamp AS TIMESTAMP) AS transaction_timestamp,
    DATE(transaction_timestamp) AS transaction_date,

    EXTRACT(YEAR FROM transaction_timestamp) AS transaction_year,
    EXTRACT(MONTH FROM transaction_timestamp) AS transaction_month,
    EXTRACT(DAYOFWEEK FROM transaction_timestamp) AS transaction_day_of_week,

    TRIM(channel) AS channel,

    CAST(quantity AS INT64) AS quantity,
    CAST(unit_price AS NUMERIC) AS unit_price,
    CAST(discount_pct AS FLOAT64) AS discount_pct,

    CAST(gross_amount AS NUMERIC) AS gross_amount,
    CAST(discount_amount AS NUMERIC) AS discount_amount,
    CAST(net_amount AS NUMERIC) AS net_amount,
    CAST(total_cost AS NUMERIC) AS total_cost,
    CAST(profit AS NUMERIC) AS profit,

    SAFE_DIVIDE(
        CAST(profit AS FLOAT64),
        CAST(net_amount AS FLOAT64)
    ) AS profit_margin_pct,

    CASE
        WHEN net_amount < 50 THEN "Small"
        WHEN net_amount < 200 THEN "Medium"
        WHEN net_amount < 500 THEN "Large"
        ELSE "High Value"
    END AS order_value_segment,

    TRIM(category) AS category,
    TRIM(subcategory) AS subcategory,
    TRIM(brand) AS brand,

    CURRENT_TIMESTAMP() AS processed_at

FROM `novamart-retail-media.retail_bronze.transactions`

WHERE
    transaction_id IS NOT NULL
    AND customer_id IS NOT NULL
    AND product_id IS NOT NULL
    AND quantity > 0
    AND gross_amount >= 0
    AND net_amount >= 0

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY transaction_id
    ORDER BY transaction_timestamp DESC
) = 1;
