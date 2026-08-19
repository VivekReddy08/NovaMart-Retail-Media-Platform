CREATE OR REPLACE TABLE `novamart-retail-media.retail_gold.audience_features` AS

SELECT
    customer_id,
    age,
    city,
    state,
    loyalty_tier,
    preferred_channel,
    favorite_category,
    engagement_level,

    total_transactions,
    total_units,
    total_spend,
    total_profit,
    avg_order_value,
    days_since_last_purchase,

    total_web_events,
    product_views,
    searches,
    add_to_cart_events,
    checkout_events,
    web_purchase_events,
    avg_intent_score,

    campaign_impressions,
    campaign_clicks,
    campaign_conversions,

    ROUND(
        SAFE_DIVIDE(
            campaign_clicks,
            campaign_impressions
        ) * 100,
        2
    ) AS customer_ctr_pct,

    ROUND(
        SAFE_DIVIDE(
            campaign_conversions,
            campaign_clicks
        ) * 100,
        2
    ) AS customer_conversion_rate_pct,

    customer_segment,

    CASE
        WHEN customer_segment = "High Value"
            THEN "Premium Audience"

        WHEN customer_segment = "High Intent"
            THEN "Conversion Audience"

        WHEN customer_segment = "At Risk"
            THEN "Reactivation Audience"

        WHEN customer_segment = "Browser Only"
            THEN "Retargeting Audience"

        ELSE "Standard Audience"
    END AS audience_segment,

    CURRENT_TIMESTAMP() AS gold_processed_at

FROM `novamart-retail-media.retail_gold.customer_360`;
