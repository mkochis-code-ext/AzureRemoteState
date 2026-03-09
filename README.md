# Azure Remote State — Cross-Project Terraform Demo

> **Disclaimer:** This repository — including all code, documentation, guidance, and training materials — is provided purely as a demonstration. You are free to use, modify, and adapt any of its contents as you see fit; however, everything is offered as-is with no warranty or support of any kind. Use it at your own risk. Nothing in this repository constitutes professional, legal, or compliance advice. The code is not production-ready and all content should be reviewed, understood, and adapted to suit your own environment before any real-world use.

A demo repository showing how to connect one Terraform project to another project's remote state and interact with its resources. Two independent Terraform root configurations are included:

| Project | Purpose |
|---|---|
| **terraform_ALZ** | Simulates an Azure Landing Zone (ALZ) that provisions foundational infrastructure (networking, resource groups, app service) and stores its state in an Azure Storage backend. |
| **terraform** | A consumer project that reads the ALZ remote state via `terraform_remote_state`, then deploys an App Service into the ALZ-managed VNet and resource group. |

The key concept demonstrated is the `data "terraform_remote_state"` data source — it lets the consumer project look up outputs (VNet name, subnet IDs, resource group names, etc.) from the ALZ state file without duplicating or hard-coding those values.

---

## Repository Structure

```
AzureRemoteState/
├── terraform_ALZ/                        # "Landing Zone" project (deploy FIRST)
│   ├── bootstrap/                        # One-time setup: creates the Storage Account for remote state
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   ├── terraform.tfvars.example
│   │   └── README.md
│   ├── environments/
│   │   └── dev/                          # Dev environment entry point
│   │       ├── main.tf                   # Configures azurerm backend + calls project module
│   │       ├── variables.tf
│   │       ├── outputs.tf
│   │       ├── terraform.tfvars.example
│   │       └── terraform.tfvars          # Your values (git-ignored in real repos)
│   ├── modules/azurerm/                  # Reusable modules
│   │   ├── app_service/                  # App Service Plan + Linux/Windows Web App
│   │   ├── resource_group/               # Azure Resource Group
│   │   ├── storage_account/              # Storage Account + Blob Containers
│   │   └── virtual_network/              # VNet + Subnets with optional delegation
│   └── project/                          # Composition layer — wires modules together
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
├── terraform/                            # "Consumer" project (deploy SECOND)
│   ├── environments/
│   │   └── dev/                          # Dev environment entry point
│   │       ├── main.tf                   # Calls project module, passing ALZ state config
│   │       ├── variables.tf
│   │       ├── outputs.tf
│   │       ├── terraform.tfvars.example
│   │       └── terraform.tfvars
│   ├── modules/azurerm/
│   │   └── resource_group/               # Resource Group module (shared with ALZ)
│   └── project/                          # Composition layer — reads ALZ remote state
│       ├── main.tf                       # data "terraform_remote_state" lives here
│       ├── variables.tf
│       └── outputs.tf
│
├── LICENSE
└── README.md
```

### How the Layers Work

Each Terraform root follows a three-layer pattern:

1. **`environments/<env>/`** — The entry point you run `terraform apply` from. Declares providers, backend, and passes variables into the project module.
2. **`project/`** — A composition module that stitches together the lower-level resource modules and exposes a clean set of outputs.
3. **`modules/azurerm/<resource>/`** — Small, single-purpose modules (resource group, virtual network, storage account, app service).

---

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.0
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) installed and authenticated
- An Azure subscription
- Permissions to create Resource Groups, Storage Accounts, Virtual Networks, and App Services

---

## Setup & Deployment

The deployment is a **three-step process** that must be followed in order.

### Step 1 — Bootstrap the Remote State Storage

The bootstrap configuration creates the Azure Storage Account that will hold the ALZ Terraform state file.

```bash
cd terraform_ALZ/bootstrap

# Copy the example vars and fill in your values
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:

```hcl
subscription_id      = "00000000-0000-0000-0000-000000000000"  # Your Azure subscription ID
environment_prefix   = "dev"
location             = "canadacentral"
storage_account_name = "stalzstatedev"  # Must be globally unique (3-24 lowercase alphanumeric)
```

Deploy:

```bash
terraform init
terraform plan
terraform apply
```

Note the outputs — you will need `resource_group_name`, `storage_account_name`, and `container_name` for the next steps.

### Step 2 — Deploy the ALZ (Landing Zone) Project

This step provisions the core infrastructure (resource groups, VNet, subnets, App Service) and stores state in the storage backend created in Step 1.

```bash
cd terraform_ALZ/environments/dev

# Copy the example vars and fill in your values
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:

```hcl
subscription_id = "00000000-0000-0000-0000-000000000000"

# Environment
environment_prefix = "dev"
workload           = "webapp"
location           = "canadacentral"

# Networking
vnet_address_space            = ["10.0.0.0/16"]
subnet_default_prefix         = "10.0.1.0/24"
subnet_app_integration_prefix = "10.0.2.0/24"

# App Service
app_service_os_type = "Linux"
app_service_sku     = "B1"

# Tags
tags = {
  Project    = "Azure ALZ Sample"
  Owner      = "Platform Team"
  CostCenter = "Engineering"
}
```

The `backend "azurerm"` block in `main.tf` is pre-configured to point at the bootstrap storage. Verify the values match your bootstrap outputs, then deploy:

```bash
terraform init
terraform plan
terraform apply
```

> **Note:** If the backend block is commented out, uncomment it, update the values to match your bootstrap outputs, and run `terraform init -migrate-state` to move from local to remote state.

#### What Gets Created

| Resource | Naming Pattern |
|---|---|
| Resource Group (networking) | `rg-network-<env>-<suffix>` |
| Resource Group (app) | `rg-app-<env>-<suffix>` |
| Resource Group (shared) | `rg-shared-<env>-<suffix>` |
| Virtual Network | `vnet-<workload>-<env>-<suffix>` |
| Subnet (default) | `snet-default` |
| Subnet (app integration) | `snet-app-integration` (delegated to `Microsoft.Web/serverFarms`) |
| App Service Plan | `plan-<workload>-<env>-<suffix>` |
| App Service | `app-<workload>-<env>-<suffix>` |

#### Key Outputs (stored in remote state)

These outputs are what the consumer project reads via `terraform_remote_state`:

- `rg_network_name` / `rg_app_name` / `rg_shared_name` — Resource group names
- `vnet_name` — Virtual network name
- `subnet_ids` — Map of subnet names to IDs
- `app_service_name` / `app_service_default_hostname` — App Service details

### Step 3 — Deploy the Consumer Project (Remote State Demo)

This is where the remote state pattern is demonstrated. The consumer project reads the ALZ state file to discover infrastructure created in Step 2, then deploys its own App Service into the ALZ-managed VNet and shared resource group.

```bash
cd terraform/environments/dev

# Copy the example vars and fill in your values
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:

```hcl
subscription_id = "00000000-0000-0000-0000-000000000000"

# Environment
environment_prefix = "dev"
workload           = "myapp"
location           = "canadacentral"

# ALZ Remote State — must match the bootstrap/ALZ backend values
alz_state_resource_group  = "rg-state-dev"
alz_state_storage_account = "stalzstatedev"
alz_state_container       = "tfstate"
alz_state_key             = "dev.terraform.tfstate"

# App Service
app_service_os_type = "Linux"
app_service_sku     = "B1"

# Tags
tags = {
  Project    = "My App"
  Owner      = "Platform Team"
  CostCenter = "Engineering"
}
```

Deploy:

```bash
terraform init
terraform plan
terraform apply
```

#### How It Reads Remote State

In [terraform/project/main.tf](terraform/project/main.tf), the remote state is consumed like this:

```hcl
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
```

The ALZ outputs are then referenced as `local.alz.<output_name>`:

```hcl
# Look up the ALZ subnet by name
data "azurerm_subnet" "app_integration" {
  name                 = "snet-app-integration"
  resource_group_name  = local.alz.rg_network_name
  virtual_network_name = local.alz.vnet_name
}

# Deploy an App Service into the ALZ shared resource group and VNet
module "app_service" {
  source              = "../../terraform_ALZ/modules/azurerm/app_service"
  resource_group_name = local.alz.rg_shared_name
  subnet_id           = data.azurerm_subnet.app_integration.id
  # ...
}
```

---

## Clean Up

Destroy resources in **reverse order** to avoid dependency errors:

```bash
# 1. Consumer project
cd terraform/environments/dev
terraform destroy

# 2. ALZ project
cd terraform_ALZ/environments/dev
terraform destroy

# 3. Bootstrap state storage
cd terraform_ALZ/bootstrap
terraform destroy
```

---

## License

This project is licensed under the [MIT License](LICENSE).