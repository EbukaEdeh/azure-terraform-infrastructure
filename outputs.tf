output "resource_group_name" {
  value = azurerm_resource_group.this.name
}

output "vnet_id" {
  value = module.network.vnet_id
}

output "subnet_id" {
  value = module.network.subnet_id
}

output "nsg_id" {
  value = module.network.nsg_id
}

output "vm_public_ip" {
  value = module.compute.public_ip_address
}

output "storage_account_name" {
  value = module.storage.storage_account_name
}
