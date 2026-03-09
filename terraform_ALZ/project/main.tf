locals {
  actual_data_location = var.data_location != "" ? var.data_location : var.location

  # Resource group names
  rg_network_name = "rg-network-${var.environment_prefix}-${var.suffix}"
  rg_app_name     = "rg-app-${var.environment_prefix}-${var.suffix}"
  rg_shared_name  = "rg-shared-${var.environment_prefix}-${var.suffix}"
}

# -----------------------------------------------------------------------------
# Resource Groups
# -----------------------------------------------------------------------------
module "rg_network" {
  source = "../modules/azurerm/resource_group"

  name     = local.rg_network_name
  location = var.location
  tags     = var.tags
}

module "rg_app" {
  source = "../modules/azurerm/resource_group"

  name     = local.rg_app_name
  location = var.location
  tags     = var.tags
}

module "rg_shared" {
  source = "../modules/azurerm/resource_group"

  name     = local.rg_shared_name
  location = var.location
  tags     = var.tags
}

# -----------------------------------------------------------------------------
# Virtual Network
# -----------------------------------------------------------------------------
module "vnet" {
  source = "../modules/azurerm/virtual_network"

  name                = "vnet-${var.workload}-${var.environment_prefix}-${var.suffix}"
  location            = var.location
  resource_group_name = module.rg_network.name
  address_space       = var.vnet_address_space

  subnets = [
    {
      name             = "snet-default"
      address_prefixes = [var.subnet_default_prefix]
      delegation       = null
    },
    {
      name             = "snet-app-integration"
      address_prefixes = [var.subnet_app_integration_prefix]
      delegation = {
        name         = "app-service-delegation"
        service_name = "Microsoft.Web/serverFarms"
        actions      = ["Microsoft.Network/virtualNetworks/subnets/action"]
      }
    }
  ]

  tags = var.tags
}

# -----------------------------------------------------------------------------
# App Service
# -----------------------------------------------------------------------------
module "app_service" {
  source = "../modules/azurerm/app_service"

  service_plan_name   = "plan-${var.workload}-${var.environment_prefix}-${var.suffix}"
  app_name            = "app-${var.workload}-${var.environment_prefix}-${var.suffix}"
  location            = var.location
  resource_group_name = module.rg_app.name
  os_type             = var.app_service_os_type
  sku_name            = var.app_service_sku
  subnet_id           = module.vnet.subnet_ids["snet-app-integration"]
  tags                = var.tags
}
