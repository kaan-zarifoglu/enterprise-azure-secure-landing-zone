resource "azurerm_management_group_policy_set_definition" "storage_baseline" {
  name                = "storage-security-baseline"
  display_name        = "Storage Security Baseline"
  policy_type         = "Custom"
  management_group_id = azurerm_management_group.enterprise.id

  policy_definition_reference {
    policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/404c3081-a854-4457-ae30-26a93ef643f9"
    reference_id         = "require-secure-transfer"

    parameter_values = jsonencode({
      effect = {
        value = "Deny"
      }
    })
  }

  policy_definition_reference {
    policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/4fa4b6c0-31ca-4c0d-b10d-24b96f62a751"
    reference_id         = "deny-public-access"

    parameter_values = jsonencode({
      effect = {
        value = "Deny"
      }
    })
  }

  # Stage new guardrails in Audit before separately promoting them to Deny.
  policy_definition_reference {
    policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/b2982f36-99f2-4db5-8eff-283140c09693"
    reference_id         = "restrict-public-network"

    parameter_values = jsonencode({
      effect = {
        value = var.storage_public_network_effect
      }
    })
  }

  policy_definition_reference {
    policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/8c6a50c6-9ffd-4ae7-986f-5fa6111f9a54"
    reference_id         = "restrict-shared-key"

    parameter_values = jsonencode({
      effect = {
        value = var.storage_shared_key_effect
      }
    })
  }

  # A private endpoint is a related resource; audit its existence after provisioning.
  policy_definition_reference {
    policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/6edd7eda-6dd8-40f7-810d-67160c639cd9"
    reference_id         = "audit-private-link"

    parameter_values = jsonencode({
      effect = {
        value = "AuditIfNotExists"
      }
    })
  }
}

resource "azurerm_management_group_policy_assignment" "storage_baseline" {
  name                 = "storage-baseline"
  display_name         = "Workload Storage Security Baseline"
  management_group_id  = azurerm_management_group.enterprise_children["workloads"].id
  policy_definition_id = azurerm_management_group_policy_set_definition.storage_baseline.id

  enforce = true
}
