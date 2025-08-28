SELECT 
    date,
    platform,
    account,
    campaign,
    country,
    device,
    spend,
    clicks,
    impressions,
    conversions,
    conversions * 100 as revenue,
    _AIRBYTE_EXTRACTED_AT::TIMESTAMP as airbyte_loaded_at
FROM {{ source('ads_data', 'ads_spend') }}