output "hub_vnet_id" {
  description = "ARM resource ID of the hub virtual network for peering."
  value       = azurerm_virtual_network.hub.id
}

output "hub_vnet_name" {
  description = "Name of the hub virtual network."
  value       = azurerm_virtual_network.hub.name
}

output "hub_resource_group_name" {
  description = "Resource group containing the hub network."
  value       = azurerm_resource_group.connectivity.name
}

output "shared_services_subnet_id" {
  description = "ARM resource ID of the hub shared-services subnet."
  value       = azurerm_subnet.shared_services.id
}

output "blob_private_dns_zone_id" {
  description = "ARM resource ID of the centrally managed Blob private DNS zone."
  value       = azurerm_private_dns_zone.blob.id
}
