CREATE OR REPLACE TABLE `novamart-retail-media.retail_gold.customer_360` AS

WITH transaction_metrics AS (
    SELECT
        customer_id,
        COUNT(*) AS total_transactions,
        SUM(quantity) AS total_units,
        ROUND(SUM(net_amount), 2) AS total_spend,
        ROUND(SUM(profit), 2) AS total_profit,
        ROUND(AVG(net_amount), 2) AS avg_order_value,

        MAX(transaction_timestamp) AS last_purchase_timestamp,

        DATE_DIFF(
            CURRENT_DATE(),
            MAX(transaction_date),
            DAY
        ) AS days_since_last_purchase,

        COUNTIF(
            transaction_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
        ) AS transactions_30d,

        COUNTIF(
            transaction_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY)
        ) AS transactions_90d,

        ROUND(
            SUM(
                CASE
                    WHEN transaction_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
                    THEN net_amount
                    ELSE 0
                END
            ),
            2
        ) AS spend_30d,

        ROUND(
            SUM(
                CASE
                    WHEN transaction_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY)
                    THEN net_amount
                    ELSE 0
                END
            ),
            2
        ) AS spend_90d

    FROM `novamart-retail-media.retail_silver.transactions`
    GROUP BY customer_id
),

web_metrics AS (
    SELECT
        customer_id,

        COUNT(*) AS total_web_events,
        COUNT(DISTINCT session_id) AS total_sessions,

        COUNTIF(event_type = "product_view") AS product_views,
        COUNTIF(event_type = "search") AS searches,
        COUNTIF(event_type = "wishlist") AS wishlist_events,
        COUNTIF(event_type = "add_to_cart") AS add_to_cart_events,
        COUNTIF(event_type = "checkout") AS checkout_events,
        COUNTIF(event_type = "purchase") AS web_purchase_events,

        SUM(intent_score) AS total_intent_score,
        ROUND(AVG(intent_score), 2) AS avg_intent_score,

        MAX(event_timestamp) AS last_web_activity,

        COUNTIF(
            event_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
        ) AS web_events_30d

    FROM `novamart-retail-media.retail_silver.web_events`
    GROUP BY customer_id
),

campaign_metrics AS (
    SELECT
        customer_id,

        SUM(impression_flag) AS campaign_impressions,
        SUM(click_flag) AS campaign_clicks,
        SUM(conversion_flag) AS campaign_conversions,

        ROUND(
            SUM(attributed_revenue),
            2
        ) AS campaign_attributed_revenue,

        ROUND(
            SAFE_DIVIDE(
                SUM(click_flag),
                SUM(impression_flag)
            ),
            4
        ) AS customer_ctr,

        ROUND(
            SAFE_DIVIDE(
                SUM(conversion_flag),
                SUM(click_flag)
            ),
            4
        ) AS customer_conversion_rate

    FROM `novamart-retail-media.retail_silver.campaign_events`
    GROUP BY customer_id
)

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.age,
    c.age_group,
    c.city,
    c.state,
    c.loyalty_tier,
    c.preferred_channel,
    c.favorite_category,

    c.engagement_level,
    c.discount_sensitivity,

    c.electronics_affinity,
    c.sports_fitness_affinity,
    c.fashion_affinity,
    c.beauty_affinity,
    c.home_kitchen_affinity,
    c.grocery_affinity,
    c.pet_supplies_affinity,

    COALESCE(t.total_transactions, 0) AS total_transactions,
    COALESCE(t.total_units, 0) AS total_units,
    COALESCE(t.total_spend, 0) AS total_spend,
    COALESCE(t.total_profit, 0) AS total_profit,
    COALESCE(t.avg_order_value, 0) AS avg_order_value,

    t.last_purchase_timestamp,
    COALESCE(t.days_since_last_purchase, 9999) AS days_since_last_purchase,

    COALESCE(t.transactions_30d, 0) AS transactions_30d,
    COALESCE(t.transactions_90d, 0) AS transactions_90d,
    COALESCE(t.spend_30d, 0) AS spend_30d,
    COALESCE(t.spend_90d, 0) AS spend_90d,

    COALESCE(w.total_web_events, 0) AS total_web_events,
    COALESCE(w.total_sessions, 0) AS total_sessions,
    COALESCE(w.product_views, 0) AS product_views,
    COALESCE(w.searches, 0) AS searches,
    COALESCE(w.wishlist_events, 0) AS wishlist_events,
    COALESCE(w.add_to_cart_events, 0) AS add_to_cart_events,
    COALESCE(w.checkout_events, 0) AS checkout_events,
    COALESCE(w.web_purchase_events, 0) AS web_purchase_events,
    COALESCE(w.total_intent_score, 0) AS total_intent_score,
    COALESCE(w.avg_intent_score, 0) AS avg_intent_score,
    w.last_web_activity,
    COALESCE(w.web_events_30d, 0) AS web_events_30d,

    COALESCE(cm.campaign_impressions, 0) AS campaign_impressions,
    COALESCE(cm.campaign_clicks, 0) AS campaign_clicks,
    COALESCE(cm.campaign_conversions, 0) AS campaign_conversions,
    COALESCE(cm.campaign_attributed_revenue, 0) AS campaign_attributed_revenue,
    COALESCE(cm.customer_ctr, 0) AS customer_ctr,
    COALESCE(cm.customer_conversion_rate, 0) AS customer_conversion_rate,

    CASE
        WHEN COALESCE(t.total_spend, 0) >= 2000
             AND c.engagement_level >= 0.70
        THEN "High Value"

        WHEN COALESCE(w.avg_intent_score, 0) >= 2.5
             AND COALESCE(t.days_since_last_purchase, 9999) <= 60
        THEN "High Intent"

        WHEN COALESCE(t.days_since_last_purchase, 9999) > 180
             AND COALESCE(t.total_transactions, 0) > 0
        THEN "At Risk"

        WHEN COALESCE(t.total_transactions, 0) = 0
             AND COALESCE(w.total_web_events, 0) > 0
        THEN "Browser Only"

        ELSE "Standard"
    END AS customer_segment,

    CURRENT_TIMESTAMP() AS gold_processed_at

FROM `novamart-retail-media.retail_silver.customers` c

LEFT JOIN transaction_metrics t
    ON c.customer_id = t.customer_id

LEFT JOIN web_metrics w
    ON c.customer_id = w.customer_id

LEFT JOIN campaign_metrics cm
    ON c.customer_id = cm.customer_id;
