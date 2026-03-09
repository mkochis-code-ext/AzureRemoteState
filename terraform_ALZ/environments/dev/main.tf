terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }

  # Uncomment after running the bootstrap configuration to create the state storage.
  # Update the values to match your bootstrap outputs.
  # Then run: terraform init -migrate-state
  #
  backend "azurerm" {
    resource_group_name  = "rg-state-dev"
    storage_account_name = "stalzstatedev"
    container_name       = "tfstate"
    key                  = "dev.terraform.tfstate"
    use_azuread_auth     = true
  }
}

provider "azurerm" {
  subscription_id = var.subscription_id
  features {}
}

# Generate random suffix for uniqueness
resource "random_string" "suffix" {
  length  = 3
  special = false
  upper   = false
}

locals {
  suffix = random_string.suffix.result
  tags = merge(
    var.tags,
    {
      Environment = var.environment_prefix
      ManagedBy   = "Terraform"
    }
  )
}

# Call project module
module "project" {
  source = "../../project"

  environment_prefix            = var.environment_prefix
  suffix                        = local.suffix
  tags                          = local.tags
  workload                      = var.workload
  location                      = var.location
  data_location                 = var.data_location
  vnet_address_space            = var.vnet_address_space
  subnet_default_prefix         = var.subnet_default_prefix
  subnet_app_integration_prefix = var.subnet_app_integration_prefix
  app_service_os_type           = var.app_service_os_type
  app_service_sku               = var.app_service_sku
}
