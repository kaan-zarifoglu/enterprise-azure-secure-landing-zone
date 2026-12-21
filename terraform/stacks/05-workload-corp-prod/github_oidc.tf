# Optional, deliberately read-only federation proof. The CI identity must not
# reuse the workload's managed identity or obtain remote-state/data-plane access.
resource "azurerm_user_assigned_identity" "github_oidc_reader" {
  count = var.github_oidc_repository == null ? 0 : 1

  name                = "id-alz-corp-github-reader-weu"
  location            = azurerm_resource_group.workload.location
  resource_group_name = azurerm_resource_group.workload.name
  tags                = merge(var.tags, { purpose = "github-oidc-readonly-validation" })
}

resource "azurerm_federated_identity_credential" "github_oidc_reader" {
  count = var.github_oidc_repository == null ? 0 : 1

  name                      = "github-oidc-readonly"
  user_assigned_identity_id = azurerm_user_assigned_identity.github_oidc_reader[0].id
  issuer                    = "https://token.actions.githubusercontent.com"
  audience                  = ["api://AzureADTokenExchange"]
  subject                   = "repo:${var.github_oidc_repository}:environment:oidc-readonly"
}

resource "azurerm_role_assignment" "github_oidc_reader" {
  count = var.github_oidc_repository == null ? 0 : 1

  scope                = azurerm_resource_group.workload.id
  role_definition_name = "Reader"
  principal_id         = azurerm_user_assigned_identity.github_oidc_reader[0].principal_id
  principal_type       = "ServicePrincipal"
}
