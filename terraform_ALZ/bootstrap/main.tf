terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  subscription_id = var.subscription_id
  features {}
}

locals {
  tags = {
    Environment = var.environment_prefix
    ManagedBy   = "Terraform"
    Purpose     = "State Management"
  }
}

# Resource group for Terraform state
module "rg_state" {
  source = "../modules/azurerm/resource_group"

  name     = "rg-state-${var.environment_prefix}"
  location = var.location
  tags     = local.tags
}

# Storage account for Terraform state
module "state_storage" {
  source = "../modules/azurerm/storage_account"

  name                = var.storage_account_name
  location            = var.location
  resource_group_name = module.rg_state.name
  account_tier        = "Standard"
  replication_type    = "LRS"
  containers          = ["tfstate"]
  tags                = local.tags
}
