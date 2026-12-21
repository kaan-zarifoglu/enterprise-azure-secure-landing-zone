# Export data-plane logs from the Blob service child resource, not the storage
# account management plane. Reuse the security stack's ARM resource ID contract.
resource "azurerm_monitor_diagnostic_setting" "blob_security_logs" {
  name                       = "diag-corp-blob-security"
  target_resource_id         = "${azurerm_storage_account.workload_data.id}/blobServices/default"
  log_analytics_workspace_id = var.security_workspace_resource_id

  # The Blob service categories map to StorageBlobLogs. Azure did not retain
  # the optional explicit destination-type field on readback; omit it rather
  # than repeatedly requesting a non-persisted setting. Verify the table by KQL.

  dynamic "enabled_log" {
    for_each = toset(["StorageRead", "StorageWrite", "StorageDelete"])

    content {
      category = enabled_log.value
    }
  }
}
