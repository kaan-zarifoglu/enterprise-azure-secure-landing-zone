# Configure only after the existing Security workspace is deployed. Keep
# bootstrap independent of other roots' state files; cost approval is required.
resource "azurerm_monitor_diagnostic_setting" "state_blob_security_logs" {
  count                      = var.security_workspace_resource_id == null ? 0 : 1
  name                       = "diag-tfstate-blob-security"
  target_resource_id         = "${azurerm_storage_account.state.id}/blobServices/default"
  log_analytics_workspace_id = var.security_workspace_resource_id

  dynamic "enabled_log" {
    for_each = toset(["StorageRead", "StorageWrite", "StorageDelete"])
    content {
      category = enabled_log.value
    }
  }
}
