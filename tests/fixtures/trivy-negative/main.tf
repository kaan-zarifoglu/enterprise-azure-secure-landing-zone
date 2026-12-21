# SCANNER TEST FIXTURE ONLY. Never initialise, plan or apply this directory.
# Intentionally insecure configuration used to prove the production scan gate
# rejects a critical storage firewall finding. It contains no real Azure IDs.
resource "azurerm_storage_account" "negative_canary" {
  name                            = "exampletestcanaryonly"
  resource_group_name             = "rg-test-fixture-never-deploy"
  location                        = "westeurope"
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  account_kind                    = "StorageV2"
  https_traffic_only_enabled      = true
  min_tls_version                 = "TLS1_2"
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false
  public_network_access_enabled   = true
  # Deliberately omit default-deny network ACLs to trigger AZU-0012.
}
