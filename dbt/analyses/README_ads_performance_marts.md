# Ads Performance Data Marts

## Overview
This directory contains comprehensive data marts for analyzing advertising performance metrics with period-over-period comparisons. The marts automatically calculate rolling 30-day periods and provide both detailed analysis and executive summaries.

## Data Marts

### 1. ads_performance_30day_comparison.sql
**Purpose**: Comprehensive analysis with all metrics and detailed breakdowns
**Materialization**: Table in `data_marts` schema

**Features**:
- **Period Comparison**: Last 30 days vs Prior 30 days
- **Complete Metrics**: Spend, Revenue, Clicks, Impressions, Conversions
- **Performance KPIs**: CTR, CPC, CPM, Conversion Rate, Cost per Conversion, ROAS
- **Delta Analysis**: Absolute changes and percentage changes
- **Visual Indicators**: Emoji trends for quick assessment
- **Granular Breakdown**: Platform, Account, Campaign, Country, Device

### 2. ads_performance_executive_summary.sql ⭐ **RECOMMENDED**
**Purpose**: Compact executive dashboard format for performance reviews
**Materialization**: Table in `data_marts` schema

**Features**:
- **Compact Table Format**: Perfect for executive dashboards
- **Key Metrics**: Focus on essential business KPIs
- **Trend Indicators**: Visual performance assessment
- **Period Comparison**: Current vs Prior 30 days
- **Business Intelligence**: Revenue, ROAS, and efficiency metrics

## Key Metrics Included

### Volume Metrics
- **Spend**: Total advertising expenditure
- **Revenue**: Total revenue generated
- **Clicks**: Total click-throughs
- **Impressions**: Total ad views
- **Conversions**: Total conversions

### Performance Metrics
- **CTR (Click-Through Rate)**: Clicks / Impressions × 100
- **CPC (Cost Per Click)**: Spend / Clicks
- **CPM (Cost Per Mille)**: Spend / Impressions × 1000
- **Conversion Rate**: Conversions / Clicks × 100
- **Cost Per Conversion**: Spend / Conversions
- **ROAS (Return on Ad Spend)**: Revenue / Spend × 100

### Analysis Dimensions
- **Platform**: Google, Meta
- **Account**: AcctA, AcctB, AcctC
- **Campaign**: Prospecting, Brand_Search, Generic_Search, Retargeting
- **Country**: US, CA, MX, BR
- **Device**: Desktop, Mobile

## Visual Indicators

### Trend Indicators (📈📉➡️)
- **📈**: Improvement (higher values)
- **📉**: Decline (lower values)
- **➡️**: No change

### Performance Indicators (🟢🔴🟡)
- **🟢**: Better performance
- **🔴**: Worse performance
- **🟡**: No change

## Usage Examples

### Executive Dashboard
```sql
-- Top performing campaigns by revenue
SELECT * FROM ads_performance_executive_summary 
WHERE revenue_current > 1000 
ORDER BY revenue_pct_change DESC;

-- High ROAS campaigns
SELECT * FROM ads_performance_executive_summary 
WHERE roas_current > 200;
```

### Performance Analysis
```sql
-- Underperforming campaigns
SELECT * FROM ads_performance_executive_summary 
WHERE spend_pct_change < -10 
AND ctr_pct_change < -5;

-- Account-level performance
SELECT 
    account,
    SUM(revenue_current) as total_revenue,
    AVG(roas_current) as avg_roas,
    SUM(spend_current) as total_spend
FROM ads_performance_executive_summary 
GROUP BY account;
```

### Campaign Optimization
```sql
-- High spend, low ROAS campaigns
SELECT * FROM ads_performance_executive_summary 
WHERE spend_current > 500 
AND roas_current < 100;

-- Improving vs declining campaigns
SELECT 
    campaign,
    COUNT(CASE WHEN revenue_trend = '📈' THEN 1 END) as improving,
    COUNT(CASE WHEN revenue_trend = '📉' THEN 1 END) as declining
FROM ads_performance_executive_summary 
GROUP BY campaign;
```

## Data Refresh
- **Automatic Periods**: Always shows last 30 days vs prior 30 days
- **Real-time Updates**: Based on latest data in staging
- **Incremental Processing**: Efficient updates for large datasets

## Schema Information
- **Schema**: `data_marts`
- **Dependencies**: `stg__ads_spend`
- **Update Frequency**: Daily (or as staging data updates)
- **Data Retention**: Rolling 60-day window for comparisons

## Business Value
1. **Performance Monitoring**: Track campaign effectiveness over time
2. **Optimization Insights**: Identify high and low-performing campaigns
3. **Budget Allocation**: Make data-driven spending decisions
4. **ROI Analysis**: Understand return on advertising investment
5. **Executive Reporting**: Provide clear performance summaries for stakeholders

## Technical Notes
- Uses Snowflake date functions for period calculations
- Handles NULL values gracefully with NULLIF functions
- Optimized for performance with proper indexing recommendations
- Follows dbt best practices for materialization and documentation
