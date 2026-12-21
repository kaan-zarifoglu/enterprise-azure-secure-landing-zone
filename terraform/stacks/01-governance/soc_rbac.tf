# The SOC reads the dedicated security workspace, not workload resources or
# the management workspace. Membership is managed via approved identity processes.
resource "azuread_group" "soc_log_readers" {
  display_name            = "sg-azure-soc-log-readers"
  description             = "Approved SOC analysts with read-only log query access to the central security workspace."
  security_enabled        = true
  prevent_duplicate_names = true
}

resource "azurerm_role_assignment" "soc_log_readers" {
  count = var.security_workspace_resource_id == null ? 0 : 1

  scope                = var.security_workspace_resource_id
  role_definition_name = "Log Analytics Data Reader"
  principal_id         = azuread_group.soc_log_readers.object_id
  principal_type       = "Group"
}
