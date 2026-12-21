resource "azurerm_monitor_diagnostic_setting" "activity_logs" {
  for_each = var.monitored_subscriptions

  name                       = "diag-activity-${each.key}"
  target_resource_id         = "/subscriptions/${each.value}"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law-alz-management.id

  dynamic "enabled_log" {
    for_each = toset([
      "Administrative",
      "Security",
      "ServiceHealth",
      "Alert",
      "Recommendation",
      "Policy",
      "Autoscale",
      "ResourceHealth"
    ])

    content {
      category = enabled_log.value
    }
  }
}