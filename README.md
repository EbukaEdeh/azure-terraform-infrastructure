# Project 1 — Infrastructure & Automation (Terraform)

VNet, NSGs, a VM, storage, and remote state — the classic "prove you can write real
IaC" project. Every line of this can be authored and proven correct with **zero**
Azure access. The only step that needs a live subscription is the final `apply`,
which you do once on go-live day.

## What this proves to a hiring manager

Anyone can click through the Azure Portal to make a VM. This project proves you
think in terms of: reusable modules, variables instead of hardcoded values, state
management (and why local state is dangerous for anything beyond a solo demo), and
least-privilege networking (NSGs that only open what's needed, not `0.0.0.0/0`).

## Architecture

```mermaid
flowchart TB
    subgraph rg[Resource Group]
        subgraph vnet[VNet 10.0.0.0/16]
            subnet1[Subnet: app 10.0.1.0/24]
        end
        nsg[NSG: allow 22/443 from your IP only]
        vm[VM: Standard_B1s -- free-tier eligible]
        sa[Storage Account: Standard_LRS]
    end
    tfstate[Remote state: separate Storage Account + container, blob lease locking]
    nsg --- subnet1
    vm --- subnet1
    vm --- sa
```

## Repo structure

GitHub repo name: **azure-terraform-infrastructure**

```
azure-terraform-infrastructure/
├── backend.tf.example      # remote state config, activated on go-live day
├── providers.tf
├── variables.tf
├── main.tf
├── modules/
│   ├── network/            # vnet, subnet, nsg
│   ├── compute/             # vm, nic, public ip
│   └── storage/             # storage account
├── outputs.tf
├── terraform.tfvars.example
├── .tflint.hcl
└── README.md
```

## Phase 0 — write the code (local, $0)

Install once, free, no account needed:
- Terraform CLI
- Azure CLI (`az`) — installing it needs no subscription, just useful for `az login`
  later
- `tflint`
- `checkov` or `tfsec` (either is fine; checkov has broader multi-cloud policy checks)

`providers.tf`:
```hcl
terraform {
  required_version = ">= 1.9.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.116"
    }
  }
}

provider "azurerm" {
  features {}
}
```

`variables.tf` (excerpt — keep everything a variable, nothing hardcoded):
```hcl
variable "location" {
  type    = string
  default = "westeurope"
}

variable "vnet_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "allowed_admin_ip" {
  description = "Your home fiber public IP, /32 only — never 0.0.0.0/0"
  type        = string
}

variable "vm_size" {
  type    = string
  default = "Standard_B1s" # free-tier eligible, 12 months
}
```

`modules/network/main.tf` (excerpt):
```hcl
resource "azurerm_network_security_group" "this" {
  name                = "${var.name_prefix}-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name

  security_rule {
    name                       = "AllowSSHFromAdminIP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.allowed_admin_ip
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "DenyAllInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}
```

The explicit `DenyAllInbound` at the bottom priority is the detail that signals
seniority — NSGs deny by default already, but writing it explicitly documents intent
and is a common ask in interviews ("walk me through your NSG rules").

## Phase 1 — local validation loop ($0)

Run these after every change, this is your entire feedback loop until go-live day:

```bash
terraform fmt -recursive
terraform init -backend=false      # no state backend needed to validate syntax
terraform validate
tflint --init && tflint --recursive
checkov -d . --compact             # or: tfsec .
```

`checkov`/`tfsec` will flag real things worth fixing even without a live account —
e.g. "storage account allows public blob access", "NSG rule too permissive", "no
diagnostic settings configured." Fixing a few of these and noting *why* in the README
is a strong, honest talking point: "I ran a static security scan against my own IaC
and hardened these three findings before ever deploying."

## Phase 2 — mocked plan in CI ($0)

Covered in Project 3's README (`pr-validate.yml`). Wire this repo's `infra/` folder
into that pipeline so every PR gets `fmt`/`validate`/`tflint`/`checkov` for free,
automatically, before you ever touch a real subscription.

## Phase 3 — go-live day (needs Azure access)

1. `az login`
2. Create the remote state backend manually once (chicken-and-egg — state storage
   can't be created by the Terraform it's storing state for):
   ```bash
   az group create -n tfstate-rg -l westeurope
   az storage account create -n tfstate<uniqueid> -g tfstate-rg -l westeurope --sku Standard_LRS
   az storage container create -n tfstate --account-name tfstate<uniqueid>
   ```
3. Rename `backend.tf.example` → `backend.tf`, fill in the storage account name.
4. `terraform init -migrate-state` (this is a real, demonstrable skill — moving from
   local to remote state is a common early-career Terraform mistake to have already
   fixed).
5. `terraform plan -out=tfplan`, review it line by line, `terraform apply tfplan`.
6. Take your screenshots: Resource Group overview, NSG rules blade, VM overview,
   storage account, and the `terraform state list` output.
7. **Before the day ends:** `terraform destroy` for everything except the state
   storage account (or destroy that too and start clean next time — your call).
   Set a budget alert on the subscription first (Cost Management → Budgets → $5
   threshold with email alert) as a safety net regardless.

## Interview talking points this project should give you

- "Why remote state and not local state" → state locking, team safety, avoiding
  drift when two people run apply at once.
- "Why B1s and not something bigger" → free-tier eligibility, right-sizing for the
  workload, cost-consciousness under a real budget constraint (yours).
- "What would you change for production" → separate state per environment, use a
  service principal with least-privilege scoped role instead of your own login,
  add a `prevent_destroy` lifecycle block on the storage account, split the
  monolithic `main.tf` into environment-specific root modules calling the shared
  `modules/`.
