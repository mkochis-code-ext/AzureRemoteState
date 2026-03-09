variable "environment_prefix" {
  description = "Environment prefix"
  type        = string
}

variable "suffix" {
  description = "Random suffix for uniqueness"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
}

variable "workload" {
  description = "Workload name"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

# ----- ALZ Remote State -----

variable "alz_state_resource_group" {
  description = "Resource group name of the ALZ state storage account"
  type        = string
}

variable "alz_state_storage_account" {
  description = "Storage account name for ALZ remote state"
  type        = string
}

variable "alz_state_container" {
  description = "Blob container name for ALZ remote state"
  type        = string
  default     = "tfstate"
}

variable "alz_state_key" {
  description = "Blob key (filename) for ALZ remote state"
  type        = string
  default     = "dev.terraform.tfstate"
}

# ----- App Service -----

variable "app_service_os_type" {
  description = "OS type for the App Service Plan (Linux or Windows)"
  type        = string
  default     = "Linux"
}

variable "app_service_sku" {
  description = "SKU for the App Service Plan"
  type        = string
  default     = "B1"
}
