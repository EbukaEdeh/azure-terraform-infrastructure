variable "name_prefix" {
  description = "Short prefix applied to every resource name created by this module."
  type        = string
}

variable "location" {
  description = "Azure region for all resources in this module."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group these resources are created in."
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet the VM's network interface attaches to."
  type        = string
}

variable "vm_size" {
  description = "VM SKU, e.g. Standard_B1s."
  type        = string
}

variable "admin_username" {
  description = "Local admin username on the VM."
  type        = string
}

variable "admin_ssh_public_key" {
  description = "Public half of an SSH key pair used for VM login."
  type        = string
}
