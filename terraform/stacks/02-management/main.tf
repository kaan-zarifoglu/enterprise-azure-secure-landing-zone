# Management — intentionally resource-free starter.
# TODO: Implement operational monitoring workspace and configuration; export the workspace ID for approved diagnostic settings.


resource "azurerm_resource_group" "rg-law" {
  name     = "rg-alz-management-weu"
  location = var.location
}

resource "azurerm_log_analytics_workspace" "law-alz-management" {
  name                            = "law-alz-management-weu"
  location                        = azurerm_resource_group.rg-law.location
  resource_group_name             = azurerm_resource_group.rg-law.name
  sku                             = "PerGB2018"
  retention_in_days               = 30
  local_authentication_enabled    = false
  allow_resource_only_permissions = false
}

moved {
  from = azurerm_log_analytics_workspace.example
  to   = azurerm_log_analytics_workspace.law-alz-management
}

