# Storage account names must be globally unique, lowercase alphanumeric, 3-24 chars —
# hence the random suffix rather than relying on name_prefix alone.
resource "random_id" "suffix" {
  byte_length = 4
}

resource "azurerm_storage_account" "this" {
  name                = "${lower(replace(var.name_prefix, "/[^a-z0-9]/", ""))}${random_id.suffix.hex}"
  location            = var.location
  resource_group_name = var.resource_group_name

  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"

  # No public access to blobs by default — flagged by checkov if left open.
  allow_nested_items_to_be_public = false
}
