resource "azurerm_resource_group" "defender_export" {
  provider = azurerm.corp
  name     = "rg-alz-corp-security-export-weu"
  location = var.location
  tags = {
    project     = "enterprise-azure-secure-landing-zone"
    environment = "lab"
    owner       = "security-team"
    purpose     = "defender-continuous-export"
    managed-by  = "terraform"
  }
}

resource "azurerm_security_center_automation" "corp_assessments" {
  provider            = azurerm.corp
  name                = "ExportToWorkspace"
  location            = var.location
  resource_group_name = azurerm_resource_group.defender_export.name
  scopes              = ["/subscriptions/${var.corp_subscription_id}"]
  enabled             = true
  depends_on          = [azurerm_log_analytics_solution.defender_free]

  source {
    event_source = "Assessments"

    rule_set {
      rule {
        property_path  = "type"
        property_type  = "String"
        operator       = "Contains"
        expected_value = "Microsoft.Security/assessments"
      }
    }
  }


  action {
    type        = "Workspace"
    resource_id = lower(azurerm_log_analytics_workspace.security_logs.id)
  }

}

