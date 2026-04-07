output "resource_group_name" {
  description = "Name of the resource group created for the workload."
  value       = azurerm_resource_group.resource_group.name
}

output "function_app_name" {
  description = "Name of the Linux Function App."
  value       = azurerm_linux_function_app.function_app.name
}

output "function_app_default_hostname" {
  description = "Default hostname of the Linux Function App."
  value       = azurerm_linux_function_app.function_app.default_hostname
}

output "function_app_principal_id" {
  description = "Principal ID of the Function App user-assigned identity."
  value       = azurerm_user_assigned_identity.managed_identity.principal_id
}

output "key_vault_name" {
  description = "Name of the Key Vault."
  value       = azurerm_key_vault.key_vault.name
}

output "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics Workspace."
  value       = azurerm_log_analytics_workspace.log_analytics.id
}

output "application_insights_connection_string" {
  description = "Connection string for Application Insights."
  value       = azurerm_application_insights.application_insights.connection_string
  sensitive   = true
}

output "runtime_storage_account_name" {
  description = "Name of the Function runtime storage account."
  value       = azurerm_storage_account.storage_runtime.name
}

output "data_storage_account_name" {
  description = "Name of the data storage account when enabled."
  value       = var.enable_data_storage_account ? azurerm_storage_account.storage_data[0].name : null
}

output "sql_server_fqdn" {
  description = "Fully qualified domain name for Azure SQL Server when enabled."
  value       = var.enable_sql_backend ? azurerm_mssql_server.sql[0].fully_qualified_domain_name : null
}

output "sql_database_name" {
  description = "Azure SQL Database name when enabled."
  value       = var.enable_sql_backend ? azurerm_mssql_database.sql_database[0].name : null
}

output "logic_app_name" {
  description = "Logic App workflow name when enabled."
  value       = var.enable_logic_app ? azurerm_logic_app_workflow.logic_app[0].name : null
}

output "ai_service_endpoint" {
  description = "Endpoint for the Azure AI service account when enabled."
  value       = var.enable_ai_service ? azurerm_cognitive_account.ai[0].endpoint : null
}
