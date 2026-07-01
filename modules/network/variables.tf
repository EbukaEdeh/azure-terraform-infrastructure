variable "name_prefix" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "vnet_cidr" {
  type = string
}

variable "subnet_cidr" {
  type = string
}

variable "allowed_admin_ip" {
  description = "Single-host CIDR (/32) allowed to reach SSH/HTTPS on the app subnet."
  type        = string
}
