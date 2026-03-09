variable "subscription_id" {
  description = "Azure subscription ID to deploy resources into"
  type        = string
}

variable "environment_prefix" {
  description = "Environment prefix (e.g., dev, prod)"
  type        = string
  default     = "dev"
}

variable "workload" {
  description = "Workload name"
  type        = string
  default     = "terraform-sample"
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "canadacentral"
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    Project    = "Terraform Sample"
    Owner      = "Platform Team"
    CostCenter = "Engineering"
  }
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
