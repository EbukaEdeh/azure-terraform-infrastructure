variable "name_prefix" {
  description = "Short prefix used to derive the storage account name (lowercased, non-alphanumeric characters stripped)."
  type        = string
}

variable "location" {
  description = "Azure region for the storage account."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group the storage account is created in."
  type        = string
}
