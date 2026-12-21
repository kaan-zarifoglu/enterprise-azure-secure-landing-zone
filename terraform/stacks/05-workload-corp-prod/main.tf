# Corporate workload foundation: isolated spoke and dedicated subnets.
resource "azurerm_resource_group" "workload" {
  name     = "rg-alz-corp-prod-weu"
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "spoke" {
  name                = "vnet-alz-corp-prod-weu"
  location            = azurerm_resource_group.workload.location
  resource_group_name = azurerm_resource_group.workload.name
  address_space       = var.spoke_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "workload" {
  name                            = "snet-workload"
  virtual_network_name            = azurerm_virtual_network.spoke.name
  resource_group_name             = azurerm_resource_group.workload.name
  address_prefixes                = var.workload_address_prefixes
  default_outbound_access_enabled = false
}

resource "azurerm_subnet" "private_endpoints" {
  name                              = "snet-private-endpoints"
  virtual_network_name              = azurerm_virtual_network.spoke.name
  resource_group_name               = azurerm_resource_group.workload.name
  address_prefixes                  = var.private_endpoint_address_prefixes
  default_outbound_access_enabled   = false
  private_endpoint_network_policies = "NetworkSecurityGroupEnabled"
}
