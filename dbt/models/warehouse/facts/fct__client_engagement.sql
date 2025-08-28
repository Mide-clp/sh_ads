{{
  config(
    materialized='incremental',
    unique_key=['date', 'platform', 'account', 'campaign', 'country', 'device']
    )
}}

WITH ads_performance AS (
    SELECT 
        s.date,
        s.platform,
        s.account,
        s.campaign,
        s.country,
        s.device,
        SUM(s.spend) as spend,
        SUM(s.clicks) as clicks,
        SUM(s.impressions) as impressions,
        SUM(s.conversions) as conversions,
        SUM(s.revenue) as revenue,
        -- Calculated metrics
        CASE 
            WHEN SUM(s.impressions) > 0 THEN ROUND(SUM(s.clicks) / SUM(s.impressions) * 100, 2)
            ELSE 0 
        END as ctr_percentage,
        CASE 
            WHEN SUM(s.clicks) > 0 THEN ROUND(SUM(s.spend) / SUM(s.clicks), 2)
            ELSE 0 
        END as cpc,
        CASE 
            WHEN SUM(s.impressions) > 0 THEN ROUND(SUM(s.spend) / SUM(s.impressions) * 1000, 2)
            ELSE 0 
        END as cpm,
        CASE 
            WHEN SUM(s.clicks) > 0 THEN ROUND(SUM(s.conversions) / SUM(s.clicks) * 100, 2)
            ELSE 0 
        END as conversion_rate,
        CASE 
            WHEN SUM(s.conversions) > 0 THEN ROUND(SUM(s.spend) / SUM(s.conversions), 2)
            ELSE 0 
        END as cost_per_conversion,
        CASE
            WHEN SUM(s.revenue) > 0 THEN ROUND(SUM(s.revenue) / SUM(s.spend) * 100, 2)
            ELSE 0 
        END as return_on_adspend,
        MAX(s.source_loaded_at) as source_loaded_at
    FROM {{ ref('stg__ads_spend') }} s
    {% if is_incremental() %}
        WHERE s.source_loaded_at >= (
            SELECT MAX(source_loaded_at)
            FROM {{ this }}
        )
    {% endif %}
    GROUP BY s.date, s.platform, s.account, s.campaign, s.country, s.device
)

SELECT 
    ap.date,
    ap.platform,
    ap.account,
    ap.campaign,
    ap.country,
    ap.device,
    ap.spend,
    ap.clicks,
    ap.impressions,
    ap.conversions,
    ap.revenue,
    ap.ctr_percentage,
    ap.cpc,
    ap.cpm,
    ap.conversion_rate,
    ap.cost_per_conversion,
    ap.return_on_adspend,
    ap.source_loaded_at
FROM ads_performance ap
