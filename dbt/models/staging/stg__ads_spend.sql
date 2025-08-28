-- stg__ads_spend.sql
SELECT 
    date,
    platform,
    account,
    campaign,
    country,
    device,
    CAST(spend AS DECIMAL(10,2)) as spend,
    CAST(clicks AS INTEGER) as clicks,
    CAST(impressions AS INTEGER) as impressions,
    CAST(conversions AS INTEGER) as conversions,
    CAST(revenue AS DECIMAL(10,2)) as revenue,
    airbyte_loaded_at as source_loaded_at
FROM {{ ref('src__ads_spend') }}