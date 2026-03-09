# -----------------------------------------------------------------------------
# Read ALZ remote state
# -----------------------------------------------------------------------------
data "terraform_remote_state" "alz" {
  backend = "azurerm"
  config = {
    resource_group_name  = var.alz_state_resource_group
    storage_account_name = var.alz_state_storage_account
    container_name       = var.alz_state_container
    key                  = var.alz_state_key
    use_azuread_auth     = true
  }
}

locals {
  alz = data.terraform_remote_state.alz.outputs
}

# -----------------------------------------------------------------------------
# Reference existing ALZ subnet
# -----------------------------------------------------------------------------
data "azurerm_subnet" "app_integration" {
  name                 = "snet-app-integration"
  resource_group_name  = local.alz.rg_network_name
  virtual_network_name = local.alz.vnet_name
}

# -----------------------------------------------------------------------------
# App Service in the ALZ shared resource group
# -----------------------------------------------------------------------------
module "app_service" {
  source = "../../terraform_ALZ/modules/azurerm/app_service"

  service_plan_name   = "plan-${var.workload}-${var.environment_prefix}-${var.suffix}"
  app_name            = "app-${var.workload}-${var.environment_prefix}-${var.suffix}"
  location            = var.location
  resource_group_name = local.alz.rg_shared_name
  os_type             = var.app_service_os_type
  sku_name            = var.app_service_sku
  subnet_id           = data.azurerm_subnet.app_integration.id
  tags                = var.tags
}
