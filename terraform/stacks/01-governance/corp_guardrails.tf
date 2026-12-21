# Corp is a private application landing zone. Internet-facing platform services
# may be deployed in Connectivity under separately reviewed governance.
resource "azurerm_management_group_policy_assignment" "corp_public_ip" {
  name                 = "corp-deny-public-ip"
  display_name         = "Corp - Disallow Public IP Addresses"
  description          = "Disallow standalone public IP resources in the private Corp workload landing zone."
  management_group_id  = azurerm_management_group.corp.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/6c112d4e-5bc7-47ae-a041-ea2d9dccd749"
  enforce              = true

  parameters = jsonencode({
    listOfResourceTypesNotAllowed = {
      value = ["Microsoft.Network/publicIPAddresses"]
    }
    effect = {
      value = "Deny"
    }
  })
}

# A custom definition supports an Audit-to-Deny rollout for the exact project
# tag value on resource groups, without applying tag rules to untaggable children.
resource "azurerm_policy_definition" "corp_rg_project_tag" {
  name                = "require-rg-project-tag"
  display_name        = "Resource groups must have the approved project tag"
  description         = "Audit or deny resource groups that lack the approved project tag value for ownership and cost attribution."
  policy_type         = "Custom"
  mode                = "All"
  management_group_id = azurerm_management_group.enterprise.id

  metadata = jsonencode({
    category = "Tags"
    version  = "1.0.0"
  })

  parameters = jsonencode({
    projectTagValue = {
      type = "String"
      metadata = {
        displayName = "Approved project tag value"
        description = "The required value of the project tag on resource groups."
      }
    }
    effect = {
      type          = "String"
      allowedValues = ["Audit", "Deny"]
      defaultValue  = "Audit"
      metadata = {
        displayName = "Effect"
        description = "Review compliance in Audit before promoting to Deny."
      }
    }
  })

  policy_rule = jsonencode({
    if = {
      allOf = [
        {
          field  = "type"
          equals = "Microsoft.Resources/subscriptions/resourceGroups"
        },
        {
          anyOf = [
            {
              field  = "tags['project']"
              exists = "false"
            },
            {
              field     = "tags['project']"
              notEquals = "[parameters('projectTagValue')]"
            }
          ]
        }
      ]
    }
    then = {
      effect = "[parameters('effect')]"
    }
  })
}

resource "azurerm_management_group_policy_assignment" "corp_rg_project_tag" {
  name                 = "corp-rg-project-tag"
  display_name         = "Corp - Require Project Tag on Resource Groups"
  management_group_id  = azurerm_management_group.corp.id
  policy_definition_id = azurerm_policy_definition.corp_rg_project_tag.id
  enforce              = true

  # This is an automatically created service RG, outside the project-owned RG
  # tagging lifecycle. Exclude only its exact Corp scope from this tag policy.
  # All security/network assignments, including the Public IP deny, still apply.
  not_scopes = ["/subscriptions/${var.subscription_associations.corp}/resourceGroups/NetworkWatcherRG"]

  parameters = jsonencode({
    projectTagValue = {
      value = "enterprise-azure-secure-landing-zone"
    }
    effect = {
      value = var.corp_rg_project_tag_effect
    }
  })
}
