# ----- Resource Groups -----

output "rg_network_name" {
  description = "Name of the networking resource group"
  value       = module.rg_network.name
}

output "rg_network_id" {
  description = "ID of the networking resource group"
  value       = module.rg_network.id
}

output "rg_app_name" {
  description = "Name of the application resource group"
  value       = module.rg_app.name
}

output "rg_app_id" {
  description = "ID of the application resource group"
  value       = module.rg_app.id
}

output "rg_shared_name" {
  description = "Name of the shared resource group"
  value       = module.rg_shared.name
}

output "rg_shared_id" {
  description = "ID of the shared resource group"
  value       = module.rg_shared.id
}

# ----- Virtual Network -----

output "vnet_name" {
  description = "Name of the virtual network"
  value       = module.vnet.name
}

output "vnet_id" {
  description = "ID of the virtual network"
  value       = module.vnet.id
}

output "subnet_ids" {
  description = "Map of subnet names to IDs"
  value       = module.vnet.subnet_ids
}

# ----- App Service -----

output "app_service_name" {
  description = "Name of the App Service"
  value       = module.app_service.app_name
}

output "app_service_default_hostname" {
  description = "Default hostname of the App Service"
  value       = module.app_service.default_hostname
}

output "app_service_plan_id" {
  description = "ID of the App Service Plan"
  value       = module.app_service.service_plan_id
}
