provider "azurerm" {
  features {}

  tenant_id       = var.tenant_id
  subscription_id = var.subscription_id
}

provider "azurerm" {
  alias = "connectivity"
  features {}
  tenant_id       = var.tenant_id
  subscription_id = var.connectivity_subscription_id

}