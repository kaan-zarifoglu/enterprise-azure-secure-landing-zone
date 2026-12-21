# Connectivity foundation: central hub network and shared-services subnet.
resource "azurerm_resource_group" "connectivity" {
  name     = "rg-alz-connectivity-weu"
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "hub" {
  name                = "vnet-alz-hub-weu"
  location            = azurerm_resource_group.connectivity.location
  resource_group_name = azurerm_resource_group.connectivity.name
  address_space       = var.hub_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "shared_services" {
  name                            = "snet-shared-services"
  virtual_network_name            = azurerm_virtual_network.hub.name
  resource_group_name             = azurerm_resource_group.connectivity.name
  address_prefixes                = var.shared_services_address_prefixes
  default_outbound_access_enabled = false
}

# The 10.10.0.0/26 range is reserved in the IP plan for AzureFirewallSubnet.
# Create the dedicated subnet only when the optional firewall is approved.
