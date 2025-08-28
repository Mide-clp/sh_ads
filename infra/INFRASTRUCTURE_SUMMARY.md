# Infrastructure Technical Summary

## 🏗️ Current Infrastructure State

### Deployed Resources

#### Snowflake Data Warehouse
- **Database**: `WIDE_PLATFORM`
- **Schema**: `RAW` (landing zone for raw data)
- **Warehouse**: `WIDE_PLATFORM_WAREHOUSE` (X-SMALL, auto-suspend: 120s)
- **Integration User**: `wide_platform_user`
- **Integration Role**: `INTEGRATION_ACCOUNT_ROLE`

#### Airbyte Data Pipeline
- **Source**: PostgreSQL connection to Supabase
- **Destination**: Snowflake data warehouse
- **Connection**: `ads_spend` table with incremental sync
- **Sync Method**: Manual (on-demand)

#### PostgreSQL Source (Supabase)
- **Host**: `db.rcmzyhclgtixutmetlsz.supabase.co`
- **Database**: `postgres`
- **Schema**: `public`
- **Table**: `ads_spend`

## 🔐 Security Configuration

### Snowflake Permissions
```
INTEGRATION_DB_ROLE:
├── Full privileges on RAW schema
├── Future table privileges
├── Database USAGE and CREATE SCHEMA
└── Inherited by INTEGRATION_ACCOUNT_ROLE

INTEGRATION_ACCOUNT_ROLE:
├── Warehouse usage permissions
├── Inherits database role privileges
└── Assigned to wide_platform_user
```

### Network Security
- **PostgreSQL**: SSL required
- **Snowflake**: Standard authentication
- **Airbyte**: API key authentication

## 📊 Data Flow Architecture

```
Supabase PostgreSQL
       │
       │ ads_spend table
       ▼
   Airbyte Cloud
       │
       │ Incremental sync
       ▼
   Snowflake RAW Schema
       │
       │ dbt transformations
       ▼
   Analytics Dashboard
```

## 🛠️ Terraform Configuration Files

| File | Purpose |
|------|---------|
| `providers.tf` | Terraform provider configurations |
| `variables.tf` | Input variable definitions |
| `snowflake.tf` | Snowflake resources (DB, warehouse, users, roles) |
| `airbyte.tf` | Airbyte connections and pipelines |
| `outputs.tf` | Output values for reference |
| `terraform.tfvars` | Variable values (contains sensitive data) |


## 🔄 Sync Configuration

### Airbyte Connection Details
- **Source**: PostgreSQL with SSL
- **Destination**: Snowflake with username/password auth
- **Sync Mode**: Incremental append
- **Cursor Field**: `n8n_loaded_at`
- **Schedule**: Manual

### Data Freshness
- **Sync Frequency**: On-demand

- **Data Lag**: Depends on manual sync execution

**Last Updated**: August 28, 2025
**Terraform Version**: 1.0+
**Provider Versions**: 
- Snowflake: 2.3.0
- Airbyte: 0.4.1
