variable "name" {
  type        = string
  description = "Name of the Linux Function App"
}

variable "location" {
  type        = string
  description = "Location of the Function App"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group of the Function App"
}

variable "service_plan_id" {
  type        = string
  description = "ID of the App Service plan"
}

variable "tags" {
  type        = map(string)
  description = "Tags of Azure resources"
  default     = {}
}

variable "storage" {
  type = object({
    resource_group_name        = string
    location                   = string
    delete_retention_days      = number
    private_endpoint_subnet_id = string
    private_dns_zone_ids = object({
      blob  = string
      queue = string
      table = string
    })
  })
  description = "Environment placement, retention and private networking for the module-managed Durable Functions storage"
}

variable "subnet_id" {
  type        = string
  description = "Optional subnet ID for virtual network integration"
  default     = null
}

variable "private_endpoint_subnet_id" {
  type        = string
  description = "Optional subnet ID for the app and slot private endpoints"
  default     = null
}

variable "private_link_dns_zone_ids" {
  type        = list(string)
  description = "Private DNS zone IDs for the app and slot private endpoints"
  default     = []
}

variable "appinsights_instrumentation_key" {
  type        = string
  description = "Application Insights instrumentation key"
}

variable "publishing_basic_authentication_enabled" {
  type        = bool
  description = "Whether to enable FTP and WebDeploy publishing basic auth on the main app; null keeps provider defaults"
  default     = null
}

variable "custom_app_settings" {
  type        = map(string)
  description = "Custom app settings shared by the app and staging slot. TaskHubName is managed by the module"
  default     = {}
}

variable "sticky_app_setting_names" {
  type        = list(string)
  description = "Additional names of app settings that are local to slots. TaskHubName is always sticky"
  default     = []
}

variable "cors_allowed_origins" {
  type        = list(string)
  description = "Additional CORS allowed origins with schema http:// or https://. Azure portal is always allowed"
  default     = []
}

variable "app_staging_slot_enabled" {
  type        = bool
  description = "Staging slot enabled"
  default     = false
}
