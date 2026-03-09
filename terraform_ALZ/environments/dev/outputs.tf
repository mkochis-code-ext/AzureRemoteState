# ----- Resource Groups -----

output "rg_network_name" {
  description = "Name of the networking resource group"
  value       = module.project.rg_network_name
}

output "rg_app_name" {
  description = "Name of the application resource group"
  value       = module.project.rg_app_name
}

output "rg_shared_name" {
  description = "Name of the shared resource group"
  value       = module.project.rg_shared_name
}

# ----- Virtual Network -----

output "vnet_name" {
  description = "Name of the virtual network"
  value       = module.project.vnet_name
}

output "subnet_ids" {
  description = "Map of subnet names to IDs"
  value       = module.project.subnet_ids
}

# ----- App Service -----

output "app_service_name" {
  description = "Name of the App Service"
  value       = module.project.app_service_name
}

output "app_service_default_hostname" {
  description = "Default hostname of the App Service"
  value       = module.project.app_service_default_hostname
}
