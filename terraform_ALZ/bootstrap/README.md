# Bootstrap State Infrastructure
#
# This configuration creates the Azure resources needed to store
# Terraform remote state (resource group + storage account + container).
#
# Run this FIRST, before configuring the backend in the main environments:
#
#   cd terraform_ALZ/bootstrap
#   cp terraform.tfvars.example terraform.tfvars   # edit with your values
#   terraform init
#   terraform apply
#
# After the storage account is created, uncomment the backend block in
# environments/dev/main.tf and run:
#
#   cd ../environments/dev
#   terraform init -migrate-state
