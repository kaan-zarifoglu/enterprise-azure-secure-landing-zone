# Security — intentionally resource-free starter.
# TODO: Implement security monitoring destination and reviewed Defender settings. Enable optional Sentinel only if justified by tests and costs.
resource "azurerm_resource_group" "security" {
  name     = "rg-alz-security-weu"
  location = var.location
}

resource "azurerm_log_analytics_workspace" "security_logs" {
  name                            = "law-alz-security-weu"
  location                        = azurerm_resource_group.security.location
  resource_group_name             = azurerm_resource_group.security.name
  sku                             = "PerGB2018"
  retention_in_days               = 30
  local_authentication_enabled    = false
  allow_resource_only_permissions = false
}

resource "azurerm_log_analytics_solution" "defender_free" {
  solution_name         = "SecurityCenterFree"
  location              = var.location
  resource_group_name   = azurerm_resource_group.security.name
  workspace_resource_id = azurerm_log_analytics_workspace.security_logs.id
  workspace_name        = azurerm_log_analytics_workspace.security_logs.name

  plan {
    publisher = "Microsoft"
    product   = "OMSGallery/SecurityCenterFree"
  }
}
