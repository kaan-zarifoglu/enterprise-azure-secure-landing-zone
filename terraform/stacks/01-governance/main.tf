# Governance: adopt the existing lab hierarchy. The tenant root itself is not managed.
locals {
  enterprise_children = {
    platform  = "Platform Landing Zones"
    sandbox   = "Sandbox"
    workloads = "Workload Landing Zones"
  }
  platform_children = {
    connectivity = "Connectivity"
    management   = "Management"
    security     = "Security"
  }
  subscription_parent_ids = merge(
    { for key, group in azurerm_management_group.platform_children : key => group.id },
    {
      corp    = azurerm_management_group.corp.id
      sandbox = azurerm_management_group.enterprise_children["sandbox"].id
    }
  )
}

resource "azurerm_management_group" "enterprise" {
  name                       = "enterprise"
  display_name               = "Enterprise"
  parent_management_group_id = "/providers/Microsoft.Management/managementGroups/${var.tenant_id}"

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_management_group" "enterprise_children" {
  for_each = local.enterprise_children

  name                       = each.key
  display_name               = each.value
  parent_management_group_id = azurerm_management_group.enterprise.id

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_management_group" "platform_children" {
  for_each = local.platform_children

  name                       = each.key
  display_name               = each.value
  parent_management_group_id = azurerm_management_group.enterprise_children["platform"].id

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_management_group" "corp" {
  name                       = "corp"
  display_name               = "Corp"
  parent_management_group_id = azurerm_management_group.enterprise_children["workloads"].id

  lifecycle {
    prevent_destroy = true
  }
}

# Manage membership only, not subscription creation or billing.
resource "azurerm_management_group_subscription_association" "this" {
  for_each = var.subscription_associations

  management_group_id = local.subscription_parent_ids[each.key]
  subscription_id     = "/subscriptions/${each.value}"

  lifecycle {
    prevent_destroy = true
  }
}
