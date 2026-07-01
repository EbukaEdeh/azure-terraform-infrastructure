variable "name_prefix" {
  description = "Short prefix applied to every resource name, e.g. 'proj1-dev'."
  type        = string
  default     = "proj1-dev"
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "westeurope"
}

variable "resource_group_name" {
  description = "Name of the resource group that holds every resource in this stack."
  type        = string
  default     = "proj1-dev-rg"
}

variable "vnet_cidr" {
  description = "Address space for the virtual network."
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "Address space for the app subnet."
  type        = string
  default     = "10.0.1.0/24"
}

variable "allowed_admin_ip" {
  description = "Your public IP, /32 only. Never set this to 0.0.0.0/0."
  type        = string

  validation {
    condition     = can(cidrhost(var.allowed_admin_ip, 0)) && endswith(var.allowed_admin_ip, "/32")
    error_message = "allowed_admin_ip must be a single-host CIDR, e.g. 203.0.113.10/32."
  }
}

variable "vm_size" {
  description = "VM SKU. Standard_B1s is free-tier eligible for the first 12 months."
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Local admin username on the VM."
  type        = string
  default     = "azureadmin"
}

variable "admin_ssh_public_key" {
  description = "Public half of an SSH key pair used for VM login. Never commit the private key."
  type        = string
}
