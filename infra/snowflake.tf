resource "snowflake_warehouse" "wide_platform" {
  name              = "WIDE_PLATFORM_WAREHOUSE"
  comment           = "Data warehouse for wide_platform"
  warehouse_size    = "X-SMALL"
  auto_resume       = true
  auto_suspend      = 120
  min_cluster_count = 1
  max_cluster_count = 1
  warehouse_type    = "STANDARD"
}


resource "snowflake_database" "wide_platform" {
  name                        = "WIDE_PLATFORM"
  comment                     = "Database for wide_platform"
  data_retention_time_in_days = 1
}


resource "snowflake_schema" "wide_platform" {
  database = snowflake_database.wide_platform.name
  name     = "RAW"
  comment  = "Landing zone schema for wide_platform"
}


resource "snowflake_database_role" "third_party_role" {
  database = snowflake_database.wide_platform.name
  name     = "INTEGRATION_DB_ROLE"
  comment  = "Role for thrid party to use to access the database"
}

resource "snowflake_account_role" "integration_account_role" {
  name    = "INTEGRATION_ACCOUNT_ROLE"
  comment = "Account role that includes access to database via integration_role"
}


resource "snowflake_user" "third_party_user" {
  depends_on           = [snowflake_warehouse.wide_platform, snowflake_database.wide_platform, snowflake_schema.wide_platform, snowflake_account_role.integration_account_role]
  name                 = var.third_party_user_name
  login_name           = var.third_party_user_name
  comment              = "Third party user of the wide_platform database."
  password             = var.third_party_user_password
  disabled             = false
  display_name         = var.third_party_user_name
  email                = var.third_party_user_email
  first_name           = var.third_party_user_name
  last_name            = "xxxx"
  default_warehouse    = snowflake_warehouse.wide_platform.name
  default_role         = snowflake_account_role.integration_account_role.name
  must_change_password = false
}


resource "snowflake_grant_privileges_to_database_role" "integration_role_db_grants" {
  depends_on         = [snowflake_database_role.third_party_role]
  database_role_name = snowflake_database_role.third_party_role.fully_qualified_name
  all_privileges     = true
  with_grant_option  = true

  on_schema_object {
    future {
      object_type_plural = "TABLES"
      in_database        = snowflake_database_role.third_party_role.database
    }
  }
}


resource "snowflake_grant_privileges_to_database_role" "integration_role_schema_grants_raw" {
  depends_on         = [snowflake_database_role.third_party_role]
  all_privileges     = true
  with_grant_option  = true
  database_role_name = snowflake_database_role.third_party_role.fully_qualified_name
  on_schema {
    schema_name                = "\"${snowflake_database.wide_platform.name}\".\"${snowflake_schema.wide_platform.name}\""
  }
}


resource "snowflake_grant_privileges_to_database_role" "integration_role_schema_grants_future" {
  depends_on         = [snowflake_database_role.third_party_role]
  all_privileges     = true
  with_grant_option  = true
  database_role_name = snowflake_database_role.third_party_role.fully_qualified_name
  on_schema {
    future_schemas_in_database = snowflake_database_role.third_party_role.database
  }
}


resource "snowflake_grant_privileges_to_database_role" "db_level_grants" {
  database_role_name = snowflake_database_role.third_party_role.fully_qualified_name

  privileges  = ["USAGE", "CREATE SCHEMA"]
  on_database = snowflake_database.wide_platform.name

}


resource "snowflake_grant_database_role" "datebase_role_grant" {
  database_role_name = "\"${snowflake_database.wide_platform.name}\".\"${snowflake_database_role.third_party_role.name}\""
  parent_role_name   = snowflake_account_role.integration_account_role.name
}


resource "snowflake_grant_privileges_to_account_role" "warehouse_usage" {
  privileges = ["USAGE"]
  account_role_name = snowflake_account_role.integration_account_role.name

  on_account_object {
    object_name = snowflake_warehouse.wide_platform.name
    object_type = "WAREHOUSE"
  }
}


resource "snowflake_grant_account_role" "user_role_grant" {
  depends_on = [snowflake_account_role.integration_account_role, snowflake_user.third_party_user]
  role_name  = snowflake_account_role.integration_account_role.name
  user_name  = snowflake_user.third_party_user.name
}




