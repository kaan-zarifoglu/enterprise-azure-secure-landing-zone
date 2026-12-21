# Bootstrap uses ARM operations so storage can be configured securely before
# the deployment identity receives data-plane permissions.
data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "state" {
  name     = var.resource_group_name
  location = var.location

  lifecycle {
    prevent_destroy = true
  }

  tags = {
    project    = "enterprise-azure-secure-landing-zone"
    purpose    = "terraform-state"
    managed-by = "terraform"
  }

}

# EX-01: no trusted-service bypass for the IP-restricted state backend.
# See docs/decisions/0006-iac-security-gate.md for scope and expiry.
#trivy:ignore:AZU-0010:exp:2027-01-21
resource "azurerm_storage_account" "state" {
  name                            = var.storage_account_name
  resource_group_name             = azurerm_resource_group.state.name
  location                        = azurerm_resource_group.state.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  account_kind                    = "StorageV2"
  https_traffic_only_enabled      = true
  min_tls_version                 = "TLS1_2"
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false
  default_to_oauth_authentication = true
  public_network_access_enabled   = true

  network_rules {
    default_action = "Deny"
    bypass         = ["None"]
    ip_rules       = [var.allowed_client_ipv4]
  }

  tags = {
    project    = "enterprise-azure-secure-landing-zone"
    purpose    = "terraform-state"
    managed-by = "terraform"
  }

  lifecycle {
    prevent_destroy = true
  }

  blob_properties {
    versioning_enabled = true
    delete_retention_policy {
      days = 7
    }
    container_delete_retention_policy {
      days = 7
    }
  }
}

resource "azurerm_storage_container" "state" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_role_assignment" "state_writer" {
  scope                = azurerm_storage_container.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}