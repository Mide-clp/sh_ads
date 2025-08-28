SELECT DISTINCT
    campaign,
    CASE 
        WHEN campaign = 'Prospecting' THEN 'Customer Acquisition'
        WHEN campaign = 'Brand_Search' THEN 'Brand Awareness'
        WHEN campaign = 'Generic_Search' THEN 'Generic Search'
        WHEN campaign = 'Retargeting' THEN 'Customer Retention'
        ELSE campaign
    END as campaign_description,

    CURRENT_TIMESTAMP() as created_at
FROM {{ ref('stg__ads_spend') }}