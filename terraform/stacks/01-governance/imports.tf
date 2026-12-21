# Brownfield adoption of the hierarchy and associations verified in T-01.
# The root is deliberately not imported. Review the import-only plan before applying.
import {
  to = azurerm_management_group.enterprise
  id = "/providers/Microsoft.Management/managementGroups/enterprise"
}

import {
  for_each = local.enterprise_children
  to       = azurerm_management_group.enterprise_children[each.key]
  id       = "/providers/Microsoft.Management/managementGroups/${each.key}"
}

import {
  for_each = local.platform_children
  to       = azurerm_management_group.platform_children[each.key]
  id       = "/providers/Microsoft.Management/managementGroups/${each.key}"
}

import {
  to = azurerm_management_group.corp
  id = "/providers/Microsoft.Management/managementGroups/corp"
}

import {
  for_each = var.subscription_associations
  to       = azurerm_management_group_subscription_association.this[each.key]
  # AzureRM 5.0.0 expects the full management-group subscription ARM resource ID.
  id = "/providers/Microsoft.Management/managementGroups/${each.key}/subscriptions/${each.value}"
}
