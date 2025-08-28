SELECT DISTINCT
    platform,
    CASE 
        WHEN platform = 'Google' THEN 'Google Ads'
        WHEN platform = 'Meta' THEN 'Meta Ads'
        ELSE platform
    END as platform_name,
    CURRENT_TIMESTAMP() as created_at
FROM {{ ref('stg__ads_spend') }}