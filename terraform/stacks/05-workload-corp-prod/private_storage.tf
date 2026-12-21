# The shared Blob private DNS zone is owned by the connectivity stack.
data "azurerm_private_dns_zone" "blob" {
  provider            = azurerm.connectivity
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = data.azurerm_virtual_network.hub.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "spoke_blob" {
  provider             = azurerm.connectivity
  name                 = "link-corp-prod-blob"
  private_dns_zone_id  = data.azurerm_private_dns_zone.blob.id
  virtual_network_id   = azurerm_virtual_network.spoke.id
  registration_enabled = false
  tags                 = var.tags
}

# A stable subscription-derived suffix provides a reproducible storage name.
# Azure still checks global name availability at creation time.
locals {
  storage_account_name = "stalzcorpprod${substr(sha256(lower(var.subscription_id)), 0, 8)}"
}

# EX-02: no trusted-service bypass for the private-only workload account.
# See docs/decisions/0006-iac-security-gate.md for scope and expiry.
#trivy:ignore:AZU-0010:exp:2027-01-21
resource "azurerm_storage_account" "workload_data" {
  name                            = local.storage_account_name
  resource_group_name             = azurerm_resource_group.workload.name
  location                        = azurerm_resource_group.workload.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  account_kind                    = "StorageV2"
  https_traffic_only_enabled      = true
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false
  default_to_oauth_authentication = true
  public_network_access_enabled   = false
  tags                            = var.tags

  # Defence in depth: even if public access is later enabled, deny unmatched
  # traffic and explicitly disallow inherited trusted-service exceptions.
  network_rules {
    default_action             = "Deny"
    bypass                     = ["None"]
    ip_rules                   = []
    virtual_network_subnet_ids = []
  }
}

resource "azurerm_storage_container" "workload_data" {
  name                  = "workload-data"
  storage_account_id    = azurerm_storage_account.workload_data.id
  container_access_type = "private"
}

resource "azurerm_private_endpoint" "blob" {
  name                = "pe-alz-corp-blob-weu"
  resource_group_name = azurerm_resource_group.workload.name
  location            = azurerm_resource_group.workload.location
  subnet_id           = azurerm_subnet.private_endpoints.id
  tags                = var.tags

  private_service_connection {
    name                           = "psc-alz-corp-blob"
    private_connection_resource_id = azurerm_storage_account.workload_data.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "blob"
    private_dns_zone_ids = [data.azurerm_private_dns_zone.blob.id]
  }

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.spoke_blob,
    azurerm_subnet_network_security_group_association.private_endpoints
  ]
}
