SELECT DISTINCT
    country,
    CURRENT_TIMESTAMP() as created_at
FROM {{ ref('stg__ads_spend') }}