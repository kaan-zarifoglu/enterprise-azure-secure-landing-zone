# Add non-secret outputs required by dependent roots after implementation.
output "workspace_resource_id" {
  value = azurerm_log_analytics_workspace.law-alz-management.id
}