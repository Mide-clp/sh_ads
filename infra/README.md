# Analytics Platform Infrastructure

This Terraform configuration sets up a complete data pipeline infrastructure for the Analytics Dashboard, including Snowflake data warehouse, Airbyte for data integration, and PostgreSQL as a data source.

## 🏗️ Architecture Overview

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   PostgreSQL    │    │     Airbyte     │    │    Snowflake    │
│   (Supabase)    │───▶│   (Cloud)       │───▶│   (Data         │
│                 │    │                 │    │    Warehouse)   │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## 📋 Components

### 1. **Snowflake Data Warehouse**
- **Database**: `WIDE_PLATFORM`
- **Schema**: `RAW` (landing zone)
- **Warehouse**: `WIDE_PLATFORM_WAREHOUSE` (X-SMALL)
- **User**: `wide_platform_user` (third-party integration user)
- **Role**: `INTEGRATION_ACCOUNT_ROLE` with database-level permissions

### 2. **Airbyte Data Integration**
- **Source**: PostgreSQL connection to Supabase
- **Destination**: Snowflake data warehouse
- **Connection**: `ads_spend` table with incremental sync
- **Schedule**: Manual (on-demand syncs)

### 3. **PostgreSQL Source**
- **Provider**: Supabase
- **Database**: `postgres`
- **Schema**: `public`
- **Table**: `ads_spend` (advertising spend data)

## 🚀 Quick Start

### Prerequisites

1. **Terraform** (version >= 1.0)
2. **Snowflake Account** with admin access
3. **Airbyte Cloud** workspace
4. **Supabase** PostgreSQL database

### Installation

1. **Clone and navigate to the infra directory:**
   ```bash
   cd infra
   ```

2. **Initialize Terraform:**
   ```bash
   terraform init
   ```

3. **Configure variables:**
   ```bash
   # Copy and edit the terraform.tfvars file
   cp terraform.tfvars.example terraform.tfvars
   nano terraform.tfvars
   ```

4. **Plan the deployment:**
   ```bash
   terraform plan
   ```

5. **Apply the configuration:**
   ```bash
   terraform apply
   ```

## ⚙️ Configuration

### Required Variables

Create a `terraform.tfvars` file with the following variables:

```hcl
# Snowflake Configuration
snowflake_account         = "YOUR_SNOWFLAKE_ACCOUNT"
snowflake_organization    = "YOUR_SNOWFLAKE_ORG"
snowflake_username        = "YOUR_SNOWFLAKE_USERNAME"
snowflake_password        = "YOUR_SNOWFLAKE_PASSWORD"
snowflake_host            = "YOUR_SNOWFLAKE_HOST"

# Airbyte Configuration
airbyte_workspace_id      = "YOUR_AIRBYTE_WORKSPACE_ID"
api_key                   = "YOUR_AIRBYTE_API_KEY"
airbyte_client_id         = "YOUR_AIRBYTE_CLIENT_ID"
airbyte_client_secret     = "YOUR_AIRBYTE_CLIENT_SECRET"

# PostgreSQL/Supabase Configuration
postgres_database         = "postgres"
postgres_host             = "YOUR_SUPABASE_HOST"
postgres_username         = "postgres"
postgres_password         = "YOUR_SUPABASE_PASSWORD"

# Third-party User Configuration
third_party_user_email    = "integration@yourcompany.com"
third_party_user_password = "SECURE_PASSWORD"
```

### Optional Variables

```hcl
# Default values (can be overridden)
snowflake_role            = "accountadmin"
postgres_schema           = "public"
postgres_port             = 5432
third_party_user_name     = "wide_platform_user"
```

## 🔧 Resource Details

### Snowflake Resources

| Resource | Name | Purpose |
|----------|------|---------|
| Database | `WIDE_PLATFORM` | Main data warehouse |
| Schema | `RAW` | Landing zone for raw data |
| Warehouse | `WIDE_PLATFORM_WAREHOUSE` | Compute resources |
| User | `wide_platform_user` | Integration user |
| Role | `INTEGRATION_ACCOUNT_ROLE` | Access control |

### Airbyte Resources

| Resource | Name | Purpose |
|----------|------|---------|
| Source | `Postgres_public` | PostgreSQL connection |
| Destination | `Snowflake_raw` | Snowflake connection |
| Connection | `ads_spend` | Data pipeline |

## 🔐 Security & Permissions

### Snowflake Security Model

1. **Database Role**: `INTEGRATION_DB_ROLE`
   - Full privileges on `RAW` schema
   - Future table privileges
   - Database-level `USAGE` and `CREATE SCHEMA`

2. **Account Role**: `INTEGRATION_ACCOUNT_ROLE`
   - Warehouse usage permissions
   - Inherits database role privileges

3. **User**: `wide_platform_user`
   - Assigned integration account role
   - Default warehouse and role set



### View Current State
```bash
terraform show
```

### Check for Drift
```bash
terraform plan
```

### Update Infrastructure
```bash
terraform apply
```

### Destroy Infrastructure
```bash
terraform destroy
```

### View Outputs
```bash
terraform output
```


