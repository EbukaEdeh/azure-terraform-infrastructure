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

variable "vnet_cidr" {
  description = "Address space for the virtual network."
  type        = string
}

variable "subnet_cidr" {
  description = "Address space for the app subnet."
  type        = string
}

variable "allowed_admin_ip" {
  description = "Single-host CIDR (/32) allowed to reach SSH/HTTPS on the app subnet."
  type        = string
}
