location                    = "eastus"
environment                 = "dev"
workload_name               = "arcai"
storage_replication_type    = "LRS"
function_plan_sku_name      = "Y1"
function_python_version     = "3.11"
enable_data_storage_account = true
enable_sql_backend          = true
sql_admin_login             = "sqladminuser"
sql_admin_password          = "ChangeMe1234!"
enable_logic_app            = true
enable_ai_service           = true
ai_service_kind             = "AIServices"
ai_service_sku_name         = "S0"

tags = {
  project = "azure-arc-recommendations-ai-agent"
  owner   = "platform-team"
}

function_app_settings = {
  FUNCTIONS_WORKER_RUNTIME = "python"
}
