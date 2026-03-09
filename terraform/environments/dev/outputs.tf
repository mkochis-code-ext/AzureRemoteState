output "app_service_name" {
  description = "Name of the App Service"
  value       = module.project.app_service_name
}

output "app_service_default_hostname" {
  description = "Default hostname of the App Service"
  value       = module.project.app_service_default_hostname
}

output "alz_rg_shared_name" {
  description = "ALZ shared resource group being used"
  value       = module.project.alz_rg_shared_name
}

output "alz_vnet_name" {
  description = "ALZ virtual network being used"
  value       = module.project.alz_vnet_name
}
