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
  account_replication_type = "LRS" # cost trade-off — see docs/checkov-findings.md
  min_tls_version          = "TLS1_2"

  # No public access to blobs by default — flagged by checkov if left open.
  allow_nested_items_to_be_public = false

  # Forces Azure AD / managed identity auth instead of account access keys.
  shared_access_key_enabled = false

  # Caps how long any SAS token issued against this account can live.
  sas_policy {
    expiration_period = "01.00:00:00"
    expiration_action = "Log"
  }

  blob_properties {
    delete_retention_policy {
      days = 7
    }
    container_delete_retention_policy {
      days = 7
    }
  }
}
