resource "azurerm_management_group_policy_assignment" "allowed_locations" {
  name                 = "allowed-locations"
  display_name         = "Allowed workload locations"
  management_group_id  = azurerm_management_group.enterprise_children["workloads"].id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c"

  enforce = true

  parameters = jsonencode({
    listOfAllowedLocations = {
      value = ["westeurope"]
    }
    effect = {
      value = "Deny"
    }
  })


}