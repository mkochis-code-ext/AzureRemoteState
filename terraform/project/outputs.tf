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

output "alz_rg_shared_name" {
  description = "Name of the ALZ shared resource group (from remote state)"
  value       = local.alz.rg_shared_name
}

output "alz_vnet_name" {
  description = "Name of the ALZ virtual network (from remote state)"
  value       = local.alz.vnet_name
}
