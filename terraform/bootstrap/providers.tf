provider "azurerm" {
  features {}

  tenant_id           = var.tenant_id
  subscription_id     = var.subscription_id
  storage_use_azuread = true
  resource_providers_to_register = [
    "Microsoft.Storage"
  ]
}



