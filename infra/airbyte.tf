resource "airbyte_source_postgres" "postgres" {
  configuration = {
    database    = var.postgres_database
    host        = var.postgres_host
    username    = var.postgres_username
    password    = var.postgres_password
    port        = var.postgres_port
    source_type = "postgres"
    schemas = [
      var.postgres_schema
    ]
    ssl_mode = {
      require = {

      }
    }
    tunnel_method = {
      no_tunnel = {

      }
    }
    replication_method = {
      scan_changes_with_user_defined_cursor = {

      }
    }
  }
  name         = "Postgres_public"
  workspace_id = var.airbyte_workspace_id
}


resource "airbyte_destination_snowflake" "snowflake" {
  configuration = {
    credentials = {
      username_and_password = {
        password = snowflake_user.third_party_user.password
      }

    }
    database         = snowflake_database.wide_platform.name
    destination_type = "snowflake"
    host             = var.snowflake_host
    raw_data_schema  = snowflake_schema.wide_platform.name
    role             = snowflake_account_role.integration_account_role.name
    schema           = snowflake_schema.wide_platform.name
    username         = snowflake_user.third_party_user.name
    warehouse        = snowflake_warehouse.wide_platform.name
  }
  name         = "Snowflake_raw"
  workspace_id = var.airbyte_workspace_id
}

resource "airbyte_connection" "postgres_to_snowflake" {
  data_residency                       = "us"
  source_id                            = airbyte_source_postgres.postgres.source_id
  destination_id                       = airbyte_destination_snowflake.snowflake.destination_id
  name                                 = "ads_spend"
  namespace_definition                 = "destination"
  non_breaking_schema_updates_behavior = "propagate_columns"
  status                               = "active"
  configurations = { streams = [
    {
      name         = "ads_spend"
      cursor_field = ["n8n_loaded_at"]
      sync_mode    = "incremental_append"
    }
  ] }
  schedule = {
    schedule_type = "manual"
  }
}