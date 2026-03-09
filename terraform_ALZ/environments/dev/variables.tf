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
  default     = "eastus"
}

variable "data_location" {
  description = "Azure region for data resources (defaults to location if not specified)"
  type        = string
  default     = ""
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

# ----- Networking -----

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_default_prefix" {
  description = "Address prefix for the default subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "subnet_app_integration_prefix" {
  description = "Address prefix for the App Service VNet integration subnet"
  type        = string
  default     = "10.0.2.0/24"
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
