SELECT DISTINCT
    account,
    CASE 
        WHEN account = 'AcctA' THEN 'Account A'
        WHEN account = 'AcctB' THEN 'Account B'
        WHEN account = 'AcctC' THEN 'Account C'
        ELSE account
    END as account_name,
    CURRENT_TIMESTAMP() as created_at
FROM {{ ref('stg__ads_spend') }}