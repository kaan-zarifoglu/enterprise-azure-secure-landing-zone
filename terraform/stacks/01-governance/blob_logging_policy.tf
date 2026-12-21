# Audit related diagnostics without granting a remediation identity or letting
# policy and Terraform compete to manage the same diagnostic setting.
resource "azurerm_policy_definition" "blob_security_logging" {
  name                = "audit-blob-security-logs"
  display_name        = "Blob services should send security logs to the approved workspace"
  description         = "Audits Blob services without a diagnostic setting that sends all three data-plane log categories to the approved security workspace."
  policy_type         = "Custom"
  mode                = "All"
  management_group_id = azurerm_management_group.enterprise.id

  metadata = jsonencode({
    category = "Monitoring"
    version  = "1.0.0"
  })

  parameters = jsonencode({
    workspaceId = {
      type = "String"
      metadata = {
        displayName = "Approved security Log Analytics workspace"
        strongType  = "omsWorkspace"
      }
    }
  })

  policy_rule = jsonencode({
    if = {
      field  = "type"
      equals = "Microsoft.Storage/storageAccounts/blobServices"
    }
    then = {
      effect = "AuditIfNotExists"
      details = {
        type = "Microsoft.Insights/diagnosticSettings"
        existenceCondition = {
          allOf = concat(
            [{
              field  = "Microsoft.Insights/diagnosticSettings/workspaceId"
              equals = "[parameters('workspaceId')]"
            }],
            [for category in ["StorageRead", "StorageWrite", "StorageDelete"] : {
              count = {
                field = "Microsoft.Insights/diagnosticSettings/logs[*]"
                where = {
                  allOf = [
                    {
                      field  = "Microsoft.Insights/diagnosticSettings/logs[*].category"
                      equals = category
                    },
                    {
                      field  = "Microsoft.Insights/diagnosticSettings/logs[*].enabled"
                      equals = true
                    }
                  ]
                }
              }
              greaterOrEquals = 1
            }]
          )
        }
      }
    }
  })
}

resource "azurerm_management_group_policy_assignment" "corp_blob_security_logging" {
  count = var.security_workspace_resource_id == null ? 0 : 1

  name                 = "corp-blob-logs-audit"
  display_name         = "Corp - Audit Blob Security Logging"
  management_group_id  = azurerm_management_group.corp.id
  policy_definition_id = azurerm_policy_definition.blob_security_logging.id
  enforce              = true

  parameters = jsonencode({
    workspaceId = {
      value = var.security_workspace_resource_id
    }
  })
}
