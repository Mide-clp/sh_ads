output "database_name" {
  value = snowflake_database.wide_platform.name
}

output "schema_name" {
  value = snowflake_schema.wide_platform.name
}

output "airbyte_connection_id" {
  value = airbyte_connection.postgres_to_snowflake.connection_id
}