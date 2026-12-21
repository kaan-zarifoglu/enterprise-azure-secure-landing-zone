resource "azuread_group" "corp_readers" {
  display_name            = "sg-azure-corp-readers"
  security_enabled        = true
  prevent_duplicate_names = true
}

resource "azurerm_role_assignment" "corp_readers" {
  scope                = azurerm_management_group.corp.id
  role_definition_name = "Reader"
  principal_id         = azuread_group.corp_readers.object_id
  principal_type       = "Group"
}

