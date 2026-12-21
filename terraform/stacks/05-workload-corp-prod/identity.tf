# The workload receives a dedicated identity with no credentials embedded in code.
resource "azurerm_user_assigned_identity" "workload" {
  name                = "id-alz-corp-workload-weu"
  location            = azurerm_resource_group.workload.location
  resource_group_name = azurerm_resource_group.workload.name
  tags                = var.tags
}

# Data-plane access is deliberately scoped to one private container, not the account.
resource "azurerm_role_assignment" "workload_blob_reader" {
  scope                = azurerm_storage_container.workload_data.id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = azurerm_user_assigned_identity.workload.principal_id
  principal_type       = "ServicePrincipal"
}
