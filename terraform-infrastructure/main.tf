locals {
  prefix               = lower(replace("${var.workload_name}-${var.environment}", "_", "-"))
  compact_prefix       = substr(replace(local.prefix, "-", ""), 0, 16)
  tags                 = merge(var.tags, { environment = var.environment, workload = var.workload_name, managed_by = "terraform" })
  resource_group_name  = "${local.prefix}-rg"
  log_analytics_name   = "${local.prefix}-law"
  app_insights_name    = "${local.prefix}-appi"
  key_vault_name       = substr("${local.prefix}-kv", 0, 24)
  identity_name        = "${local.prefix}-mi"
  runtime_storage_name = substr("${local.compact_prefix}func", 0, 24)
  data_storage_name    = substr("${local.compact_prefix}data", 0, 24)
  service_plan_name    = "${local.prefix}-plan"
  function_app_name    = "${local.prefix}-func"
  sql_server_name      = substr("${local.prefix}-sql", 0, 60)
  sql_database_name    = "${local.prefix}-sqldb"
  logic_app_name       = "${local.prefix}-logic"
  ai_account_name      = substr("${local.prefix}-ai", 0, 64)
}

resource "azurerm_resource_group" "resource_group" {
  name     = local.resource_group_name
  location = var.location
  tags     = local.tags
}

resource "azurerm_log_analytics_workspace" "log_analytics" {
  name                = local.log_analytics_name
  location            = var.location
  resource_group_name = azurerm_resource_group.resource_group.name
  sku                 = var.log_analytics_sku
  retention_in_days   = var.log_retention_in_days
  tags                = local.tags
}

resource "azurerm_application_insights" "application_insights" {
  name                = local.app_insights_name
  location            = var.location
  resource_group_name = azurerm_resource_group.resource_group.name
  workspace_id        = azurerm_log_analytics_workspace.log_analytics.id
  application_type    = "web"
  tags                = local.tags
}

resource "azurerm_user_assigned_identity" "managed_identity" {
  name                = local.identity_name
  location            = var.location
  resource_group_name = azurerm_resource_group.resource_group.name
  tags                = local.tags
}

resource "azurerm_key_vault" "key_vault" {
  name                          = local.key_vault_name
  location                      = var.location
  resource_group_name           = azurerm_resource_group.resource_group.name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = "standard"
  soft_delete_retention_days    = 7
  purge_protection_enabled      = false
  enable_rbac_authorization     = true
  public_network_access_enabled = true
  tags                          = local.tags
}

resource "azurerm_storage_account" "storage_runtime" {
  name                            = local.runtime_storage_name
  location                        = var.location
  resource_group_name             = azurerm_resource_group.resource_group.name
  account_tier                    = "Standard"
  account_replication_type        = var.storage_replication_type
  account_kind                    = "StorageV2"
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = true
  shared_access_key_enabled       = true
  allow_nested_items_to_be_public = false
  tags                            = local.tags
}

resource "azurerm_storage_account" "storage_data" {
  count                           = var.enable_data_storage_account ? 1 : 0
  name                            = local.data_storage_name
  location                        = var.location
  resource_group_name             = azurerm_resource_group.resource_group.name
  account_tier                    = "Standard"
  account_replication_type        = var.storage_replication_type
  account_kind                    = "StorageV2"
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = true
  shared_access_key_enabled       = true
  allow_nested_items_to_be_public = false
  tags                            = local.tags
}

resource "azurerm_storage_container" "raw_recommendations" {
  count                 = var.enable_data_storage_account ? 1 : 0
  name                  = "raw-recommendations"
  storage_account_id    = azurerm_storage_account.storage_data[0].id
  container_access_type = "private"
}

resource "azurerm_storage_container" "enriched_recommendations" {
  count                 = var.enable_data_storage_account ? 1 : 0
  name                  = "enriched-recommendations"
  storage_account_id    = azurerm_storage_account.storage_data[0].id
  container_access_type = "private"
}

resource "azurerm_service_plan" "app_service_plan" {
  name                = local.service_plan_name
  location            = var.location
  resource_group_name = azurerm_resource_group.resource_group.name
  os_type             = "Linux"
  sku_name            = var.function_plan_sku_name
  tags                = local.tags
}

resource "azurerm_cognitive_account" "ai" {
  count                         = var.enable_ai_service ? 1 : 0
  name                          = local.ai_account_name
  location                      = var.location
  resource_group_name           = azurerm_resource_group.resource_group.name
  kind                          = var.ai_service_kind
  sku_name                      = var.ai_service_sku_name
  custom_subdomain_name         = substr(replace(local.ai_account_name, "-", ""), 0, 24)
  public_network_access_enabled = true
  tags                          = local.tags
}

resource "azurerm_mssql_server" "sql" {
  count                         = var.enable_sql_backend ? 1 : 0
  name                          = local.sql_server_name
  resource_group_name           = azurerm_resource_group.resource_group.name
  location                      = var.location
  version                       = "12.0"
  administrator_login           = var.sql_admin_login
  administrator_login_password  = var.sql_admin_password
  minimum_tls_version           = "1.2"
  public_network_access_enabled = true
  tags                          = local.tags
}

resource "azurerm_mssql_database" "sql_database" {
  count     = var.enable_sql_backend ? 1 : 0
  name      = local.sql_database_name
  server_id = azurerm_mssql_server.sql[0].id
  sku_name  = var.sql_sku_name
  tags      = local.tags
}

resource "azurerm_linux_function_app" "function_app" {
  name                       = local.function_app_name
  location                   = var.location
  resource_group_name        = azurerm_resource_group.resource_group.name
  service_plan_id            = azurerm_service_plan.app_service_plan.id
  storage_account_name       = azurerm_storage_account.storage_runtime.name
  storage_account_access_key = azurerm_storage_account.storage_runtime.primary_access_key
  https_only                 = true
  tags                       = local.tags

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.managed_identity.id]
  }

  site_config {
    application_insights_connection_string = azurerm_application_insights.application_insights.connection_string
    application_insights_key               = azurerm_application_insights.application_insights.instrumentation_key
    ftps_state                             = "Disabled"

    application_stack {
      python_version = var.function_python_version
    }
  }

  app_settings = merge(
    {
      "AzureWebJobsStorage"                    = "DefaultEndpointsProtocol=https;AccountName=${azurerm_storage_account.storage_runtime.name};AccountKey=${azurerm_storage_account.storage_runtime.primary_access_key};EndpointSuffix=core.windows.net"
      "FUNCTIONS_EXTENSION_VERSION"            = "~4"
      "FUNCTIONS_WORKER_RUNTIME"               = "python"
      "WEBSITE_RUN_FROM_PACKAGE"               = "1"
      "WORKLOAD_NAME"                          = var.workload_name
      "AZURE_CLIENT_ID"                        = azurerm_user_assigned_identity.managed_identity.client_id
      "KEY_VAULT_NAME"                         = azurerm_key_vault.key_vault.name
      "DATA_STORAGE_ACCOUNT_NAME"              = var.enable_data_storage_account ? azurerm_storage_account.storage_data[0].name : ""
      "SQL_SERVER_FQDN"                        = var.enable_sql_backend ? azurerm_mssql_server.sql[0].fully_qualified_domain_name : ""
      "SQL_DATABASE_NAME"                      = var.enable_sql_backend ? azurerm_mssql_database.sql_database[0].name : ""
      "AI_SERVICE_ENDPOINT"                    = var.enable_ai_service ? azurerm_cognitive_account.ai[0].endpoint : ""
      "APPLICATIONINSIGHTS_CONNECTION_STRING"  = azurerm_application_insights.application_insights.connection_string
    },
    var.function_app_settings
  )
}

resource "azurerm_logic_app_workflow" "logic_app" {
  count               = var.enable_logic_app ? 1 : 0
  name                = local.logic_app_name
  location            = var.location
  resource_group_name = azurerm_resource_group.resource_group.name
  enabled             = true
  tags                = local.tags
}

resource "azurerm_role_assignment" "key_vault_secrets_user" {
  scope                = azurerm_key_vault.key_vault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.managed_identity.principal_id
}

resource "azurerm_role_assignment" "data_storage_blob_contributor" {
  count                = var.enable_data_storage_account ? 1 : 0
  scope                = azurerm_storage_account.storage_data[0].id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.managed_identity.principal_id
}
