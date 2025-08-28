terraform {
  required_providers {
    snowflake = {
      source  = "snowflakedb/snowflake"
      version = "2.3.0"
    }

    airbyte = {
      source  = "airbytehq/airbyte"
      version = "0.4.1"
    }
  }
}

provider "snowflake" {
  # Configuration options
  account_name      = var.snowflake_account
  organization_name = var.snowflake_organization

  // comment out the following variables to use pass the user and passsword as variables
  user     = var.snowflake_username
  password = var.snowflake_password
  role     = var.snowflake_role
}

provider "airbyte" {
  # Configuration options

  bearer_auth = var.api_key
#  client_id     = var.airbyte_client_id
#  client_secret = var.airbyte_client_secret
}