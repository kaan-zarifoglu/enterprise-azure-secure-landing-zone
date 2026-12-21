output "management_group_ids" {
  description = "Management group resource IDs for later scoped policy and RBAC assignments."
  value = merge(
    { enterprise = azurerm_management_group.enterprise.id, corp = azurerm_management_group.corp.id },
    { for key, group in azurerm_management_group.enterprise_children : key => group.id },
    { for key, group in azurerm_management_group.platform_children : key => group.id }
  )
}
