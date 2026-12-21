provider "azurerm" {
  features {}

  tenant_id       = var.tenant_id
  subscription_id = var.subscription_id
}

provider "azurerm" {
  alias = "corp"
  features {}

  tenant_id       = var.tenant_id
  subscription_id = var.corp_subscription_id
}