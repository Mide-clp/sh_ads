SELECT DISTINCT
    device,
    CASE 
        WHEN device = 'Desktop' THEN 'Desktop Computer'
        WHEN device = 'Mobile' THEN 'Mobile Device'
        ELSE device
    END as device_name,
    CURRENT_TIMESTAMP() as created_at
FROM {{ ref('stg__ads_spend') }}