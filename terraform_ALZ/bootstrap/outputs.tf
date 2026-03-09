output "resource_group_name" {
  description = "Name of the state resource group"
  value       = module.rg_state.name
}

output "storage_account_name" {
  description = "Name of the state storage account"
  value       = module.state_storage.name
}

output "container_name" {
  description = "Name of the state blob container"
  value       = "tfstate"
}
