variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "environment_prefix" {
  description = "Environment prefix (e.g., dev, prod)"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Azure region for state resources"
  type        = string
  default     = "canadacentral"
}

variable "storage_account_name" {
  description = "Name for the state storage account (must be globally unique, 3-24 lowercase alphanumeric)"
  type        = string
}
