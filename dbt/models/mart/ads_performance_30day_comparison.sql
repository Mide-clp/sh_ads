{{
  config(
    materialized='table',
    schema='data_marts'
    )
}}

WITH ads_performance_aggregated AS (
    SELECT 
        s.date,
        s.platform,
        s.account,
        s.campaign,
        s.country,
        s.device,
        SUM(s.spend) as daily_spend,
        SUM(s.revenue) as daily_revenue,
        SUM(s.clicks) as daily_clicks,
        SUM(s.impressions) as daily_impressions,
        SUM(s.conversions) as daily_conversions,
        -- Calculated metrics
        CASE 
            WHEN SUM(s.impressions) > 0 THEN ROUND(SUM(s.clicks) / SUM(s.impressions) * 100, 2)
            ELSE 0 
        END as daily_ctr_percentage,
        CASE 
            WHEN SUM(s.clicks) > 0 THEN ROUND(SUM(s.spend) / SUM(s.clicks), 2)
            ELSE 0 
        END as daily_cpc,
        CASE 
            WHEN SUM(s.impressions) > 0 THEN ROUND(SUM(s.spend) / SUM(s.impressions) * 1000, 2)
            ELSE 0 
        END as daily_cpm,
        CASE 
            WHEN SUM(s.clicks) > 0 THEN ROUND(SUM(s.conversions) / SUM(s.clicks) * 100, 2)
            ELSE 0 
        END as daily_conversion_rate,
        CASE 
            WHEN SUM(s.conversions) > 0 THEN ROUND(SUM(s.spend) / SUM(s.conversions), 2)
            ELSE 0 
        END as daily_cost_per_conversion,
        CASE
            WHEN SUM(s.spend) > 0 THEN ROUND(SUM(s.revenue) / SUM(s.spend) * 100, 2)
            ELSE 0 
        END as daily_roas_percentage
    FROM {{ ref('stg__ads_spend') }} s
    GROUP BY 1, 2, 3, 4, 5, 6
),

daily_metrics AS (
    SELECT 
        date,
        platform,
        account,
        campaign,
        country,
        device,
        daily_spend,
        daily_clicks,
        daily_impressions,
        daily_conversions,
        daily_revenue,
        daily_ctr_percentage,
        daily_cpc,
        daily_cpm,
        daily_conversion_rate,
        daily_cost_per_conversion,
        daily_roas_percentage
    FROM ads_performance_aggregated
),

    last_30days_metrics AS (
        SELECT
            a.date,
            a.platform,
            a.account,
            a.campaign,
            a.country,
            a.device,
        
        -- Last 30 days metrics
        COALESCE(SUM(s.daily_spend), 0) as last_30days_spend,
        COALESCE(SUM(s.daily_clicks), 0) as last_30days_clicks,
        COALESCE(SUM(s.daily_impressions), 0) as last_30days_impressions,
        COALESCE(SUM(s.daily_conversions), 0) as last_30days_conversions,
        COALESCE(SUM(s.daily_revenue), 0) as last_30days_revenue,
        
        AVG(s.daily_ctr_percentage) as last_30days_avg_ctr,
        AVG(s.daily_cpc) as last_30days_avg_cpc,
        AVG(s.daily_cpm) as last_30days_avg_cpm,
        AVG(s.daily_conversion_rate) as last_30days_avg_conversion_rate,
        AVG(s.daily_cost_per_conversion) as last_30days_avg_cost_per_conversion,
        AVG(s.daily_roas_percentage) as last_30days_avg_roas

    FROM ads_performance_aggregated a
    LEFT JOIN ads_performance_aggregated s ON 
        a.platform = s.platform 
        AND a.account = s.account 
        AND a.campaign = s.campaign 
        AND a.country = s.country 
        AND a.device = s.device
        AND s.date >= DATEADD(day, -30, a.date)
        AND s.date <= a.date
    GROUP BY a.date, a.platform, a.account, a.campaign, a.country, a.device
    ),

    prior_30days_metrics AS (
        SELECT
            a.date,
            a.platform,
            a.account,
            a.campaign,
            a.country,
            a.device,
        
        -- Prior 30 days metrics (30-60 days before this date)
        COALESCE(SUM(p.daily_spend), 0) as prior_30days_spend,
        COALESCE(SUM(p.daily_clicks), 0) as prior_30days_clicks,
        COALESCE(SUM(p.daily_impressions), 0) as prior_30days_impressions,
        COALESCE(SUM(p.daily_conversions), 0) as prior_30days_conversions,
        COALESCE(SUM(p.daily_revenue), 0) as prior_30days_revenue,
        
        AVG(p.daily_ctr_percentage) as prior_30days_avg_ctr,
        AVG(p.daily_cpc) as prior_30days_avg_cpc,
        AVG(p.daily_cpm) as prior_30days_avg_cpm,
        AVG(p.daily_conversion_rate) as prior_30days_avg_conversion_rate,
        AVG(p.daily_cost_per_conversion) as prior_30days_avg_cost_per_conversion,
        AVG(p.daily_roas_percentage) as prior_30days_avg_roas

    FROM ads_performance_aggregated a
    LEFT JOIN ads_performance_aggregated p ON 
        a.platform = p.platform 
        AND a.account = p.account 
        AND a.campaign = p.campaign 
        AND a.country = p.country 
        AND a.device = p.device
        AND p.date >= DATEADD(day, -60, a.date)
        AND p.date < DATEADD(day, -30, a.date)
    GROUP BY a.date, a.platform, a.account, a.campaign, a.country, a.device
    ),

    period_aggregations AS (
        SELECT 
            l.*,
            p.prior_30days_spend,
            p.prior_30days_clicks,
            p.prior_30days_impressions,
            p.prior_30days_conversions,
            p.prior_30days_revenue,
            p.prior_30days_avg_ctr,
            p.prior_30days_avg_cpc,
            p.prior_30days_avg_cpm,
            p.prior_30days_avg_conversion_rate,
            p.prior_30days_avg_cost_per_conversion,
            p.prior_30days_avg_roas
        FROM last_30days_metrics l
        LEFT JOIN prior_30days_metrics p ON 
            l.date = p.date AND 
            l.platform = p.platform AND 
            l.account = p.account AND 
            l.campaign = p.campaign AND 
            l.country = p.country AND 
            l.device = p.device
),

period_comparison AS (
    SELECT 
        d.*,
        p.last_30days_spend,
        p.last_30days_clicks,
        p.last_30days_impressions,
        p.last_30days_conversions,
        p.last_30days_revenue,
        p.last_30days_avg_ctr,
        p.last_30days_avg_cpc,
        p.last_30days_avg_cpm,
        p.last_30days_avg_conversion_rate,
        p.last_30days_avg_cost_per_conversion,
        p.last_30days_avg_roas,
        p.prior_30days_spend,
        p.prior_30days_clicks,
        p.prior_30days_impressions,
        p.prior_30days_conversions,
        p.prior_30days_revenue,
        p.prior_30days_avg_ctr,
        p.prior_30days_avg_cpc,
        p.prior_30days_avg_cpm,
        p.prior_30days_avg_conversion_rate,
        p.prior_30days_avg_cost_per_conversion,
        p.prior_30days_avg_roas
    FROM daily_metrics d
    JOIN period_aggregations p ON 
        d.date = p.date AND 
        d.platform = p.platform AND 
        d.account = p.account AND 
        d.campaign = p.campaign AND 
        d.country = p.country AND 
        d.device = p.device
),

final_comparison AS (
    SELECT 
        date,
        platform,
        account,
        campaign,
        country,
        device,
        -- Daily metrics for this specific date
        ROUND(daily_spend, 2) as daily_spend,
        daily_clicks as daily_clicks,
        daily_impressions as daily_impressions,
        daily_conversions as daily_conversions,
        daily_revenue as daily_revenue,
        ROUND(daily_ctr_percentage, 2) as daily_ctr_percentage,
        ROUND(daily_cpc, 2) as daily_cpc,
        ROUND(daily_cpm, 2) as daily_cpm,
        ROUND(daily_conversion_rate, 2) as daily_conversion_rate,
        ROUND(daily_cost_per_conversion, 2) as daily_cost_per_conversion,
        ROUND(daily_roas_percentage, 2) as daily_roas_percentage,
        
        -- Last 30 days (current period)
        ROUND(last_30days_spend, 2) as last_30days_spend,
        last_30days_clicks as last_30days_clicks,
        last_30days_impressions as last_30days_impressions,
        last_30days_conversions as last_30days_conversions,
        ROUND(last_30days_avg_ctr, 2) as last_30days_avg_ctr,
        ROUND(last_30days_avg_cpc, 2) as last_30days_avg_cpc,
        ROUND(last_30days_avg_cpm, 2) as last_30days_avg_cpm,
        ROUND(last_30days_avg_conversion_rate, 2) as last_30days_avg_conversion_rate,
        ROUND(last_30days_avg_cost_per_conversion, 2) as last_30days_avg_cost_per_conversion,
        ROUND(last_30days_revenue, 2) as last_30days_revenue,
        ROUND(last_30days_avg_roas, 2) as last_30days_avg_roas,
        
        -- Prior 30 days (comparison period)
        ROUND(prior_30days_spend, 2) as prior_30days_spend,
        prior_30days_clicks as prior_30days_clicks,
        prior_30days_impressions as prior_30days_impressions,
        prior_30days_conversions as prior_30days_conversions,
        ROUND(prior_30days_avg_ctr, 2) as prior_30days_avg_ctr,
        ROUND(prior_30days_avg_cpc, 2) as prior_30days_avg_cpc,
        ROUND(prior_30days_avg_cpm, 2) as prior_30days_avg_cpm,
        ROUND(prior_30days_avg_conversion_rate, 2) as prior_30days_avg_conversion_rate,
        ROUND(prior_30days_avg_cost_per_conversion, 2) as prior_30days_avg_cost_per_conversion,
        ROUND(prior_30days_revenue, 2) as prior_30days_revenue,
        ROUND(prior_30days_avg_roas, 2) as prior_30days_avg_roas,
        
        -- Percentage change calculations
        CASE 
            WHEN prior_30days_spend > 0 THEN ROUND((last_30days_spend - prior_30days_spend) / prior_30days_spend * 100, 1)
            ELSE NULL 
        END as spend_pct_change,
        CASE 
            WHEN prior_30days_clicks > 0 THEN ROUND((last_30days_clicks - prior_30days_clicks) / prior_30days_clicks * 100, 1)
            ELSE NULL 
        END as clicks_pct_change,
        CASE 
            WHEN prior_30days_impressions > 0 THEN ROUND((last_30days_impressions - prior_30days_impressions) / prior_30days_impressions * 100, 1)
            ELSE NULL 
        END as impressions_pct_change,
        CASE 
            WHEN prior_30days_conversions > 0 THEN ROUND((last_30days_conversions - prior_30days_conversions) / prior_30days_conversions * 100, 1)
            ELSE NULL 
        END as conversions_pct_change,
        CASE 
            WHEN prior_30days_avg_ctr > 0 THEN ROUND((last_30days_avg_ctr - prior_30days_avg_ctr) / prior_30days_avg_ctr * 100, 1)
            ELSE NULL 
        END as ctr_pct_change,
        CASE 
            WHEN prior_30days_avg_cpc > 0 THEN ROUND((last_30days_avg_cpc - prior_30days_avg_cpc) / prior_30days_avg_cpc * 100, 1)
            ELSE NULL 
        END as cpc_pct_change,
        CASE 
            WHEN prior_30days_avg_cpm > 0 THEN ROUND((last_30days_avg_cpm - prior_30days_avg_cpm) / prior_30days_avg_cpm * 100, 1)
            ELSE NULL 
        END as cpm_pct_change,
        CASE 
            WHEN prior_30days_avg_conversion_rate > 0 THEN ROUND((last_30days_avg_conversion_rate - prior_30days_avg_conversion_rate) / prior_30days_avg_conversion_rate * 100, 1)
            ELSE NULL 
        END as conversion_rate_pct_change,
        CASE 
            WHEN prior_30days_avg_cost_per_conversion > 0 THEN ROUND((last_30days_avg_cost_per_conversion - prior_30days_avg_cost_per_conversion) / prior_30days_avg_cost_per_conversion * 100, 1)
            ELSE NULL 
        END as cost_per_conversion_pct_change,
        CASE 
            WHEN prior_30days_revenue > 0 THEN ROUND((last_30days_revenue - prior_30days_revenue) / prior_30days_revenue * 100, 1)
            ELSE NULL 
        END as revenue_pct_change,
        CASE 
            WHEN prior_30days_avg_roas > 0 THEN ROUND((last_30days_avg_roas - prior_30days_avg_roas) / prior_30days_avg_roas * 100, 1)
            ELSE NULL 
        END as roas_pct_change,
        
        -- Performance indicators
        CASE 
            WHEN last_30days_avg_ctr > prior_30days_avg_ctr THEN '🟢'
            WHEN last_30days_avg_ctr < prior_30days_avg_ctr THEN '🔴'
            ELSE '🟡'
        END as ctr_trend,
        CASE 
            WHEN last_30days_avg_cpc < prior_30days_avg_cpc THEN '🟢'
            WHEN last_30days_avg_cpc > prior_30days_avg_cpc THEN '🔴'
            ELSE '🟡'
        END as cpc_trend,
        CASE 
            WHEN last_30days_avg_conversion_rate > prior_30days_avg_conversion_rate THEN '🟢'
            WHEN last_30days_avg_conversion_rate < prior_30days_avg_conversion_rate THEN '🔴'
            ELSE '🟡'
        END as conversion_trend,
        CASE 
            WHEN last_30days_revenue > prior_30days_revenue THEN '📈'
            WHEN last_30days_revenue < prior_30days_revenue THEN '📉'
            ELSE '➡️'
        END as revenue_trend,
        CASE 
            WHEN last_30days_avg_roas > prior_30days_avg_roas THEN '🟢'
            WHEN last_30days_avg_roas < prior_30days_avg_roas THEN '🔴'
            ELSE '🟡'
        END as roas_trend,
        
        -- Metadata
        CURRENT_TIMESTAMP() as created_at,
        CONCAT(
            DATEADD(day, -30, date)::VARCHAR, 
            ' to ', 
            date::VARCHAR
        ) as last_30days_period,
        CONCAT(
            DATEADD(day, -60, date)::VARCHAR, 
            ' to ', 
            DATEADD(day, -30, date)::VARCHAR
        ) as prior_30days_period,
        date as comparison_date
        
    FROM period_comparison
)

SELECT * FROM final_comparison
ORDER BY 
    daily_spend DESC,
    platform,
    account,
    campaign
