variable "location" {
  description = "Azure region for the deployment."
  type        = string
  default     = "eastus"
}

variable "environment" {
  description = "Environment suffix used in names and tags."
  type        = string
  default     = "dev"
}

variable "workload_name" {
  description = "Short workload name used as the naming prefix."
  type        = string
  default     = "arcai"
}

variable "tags" {
  description = "Tags applied to all supported Azure resources."
  type        = map(string)
  default     = {}
}

variable "storage_replication_type" {
  description = "Replication type used by storage accounts."
  type        = string
  default     = "LRS"
}

variable "function_plan_sku_name" {
  description = "SKU for the Function App service plan. Use Y1 for consumption or EP1 for premium."
  type        = string
  default     = "Y1"
}

variable "function_python_version" {
  description = "Python version for the Linux Function App."
  type        = string
  default     = "3.11"
}

variable "function_app_settings" {
  description = "Additional Function App settings merged into the default application settings."
  type        = map(string)
  default     = {}
}

variable "enable_data_storage_account" {
  description = "Whether to create a second storage account for payloads and artifacts."
  type        = bool
  default     = true
}

variable "enable_sql_backend" {
  description = "Whether to deploy Azure SQL Server and Database for enriched recommendation persistence."
  type        = bool
  default     = true
}

variable "sql_admin_login" {
  description = "Administrator login for Azure SQL Server."
  type        = string
  default     = "sqladminuser"
}

variable "sql_admin_password" {
  description = "Administrator password for Azure SQL Server."
  type        = string
  sensitive   = true
}

variable "sql_sku_name" {
  description = "SKU for the Azure SQL Database."
  type        = string
  default     = "Basic"
}

variable "enable_logic_app" {
  description = "Whether to deploy a Logic App workflow resource."
  type        = bool
  default     = true
}

variable "enable_ai_service" {
  description = "Whether to deploy the Azure AI service account used by the solution."
  type        = bool
  default     = true
}

variable "ai_service_kind" {
  description = "Kind for the Cognitive Services account."
  type        = string
  default     = "AIServices"
}

variable "ai_service_sku_name" {
  description = "SKU for the Azure AI service account."
  type        = string
  default     = "S0"
}

variable "log_analytics_sku" {
  description = "SKU for the Log Analytics workspace."
  type        = string
  default     = "PerGB2018"
}

variable "log_retention_in_days" {
  description = "Retention period for Log Analytics in days."
  type        = number
  default     = 30
}
