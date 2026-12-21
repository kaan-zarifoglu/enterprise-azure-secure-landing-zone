output "spoke_vnet_id" {
  description = "ARM resource ID of the corporate spoke virtual network for peering."
  value       = azurerm_virtual_network.spoke.id
}

output "spoke_vnet_name" {
  description = "Name of the corporate spoke virtual network."
  value       = azurerm_virtual_network.spoke.name
}

output "spoke_resource_group_name" {
  description = "Resource group containing the corporate spoke network."
  value       = azurerm_resource_group.workload.name
}

output "workload_subnet_id" {
  description = "ARM resource ID of the workload subnet."
  value       = azurerm_subnet.workload.id
}

output "private_endpoint_subnet_id" {
  description = "ARM resource ID of the private-endpoint subnet."
  value       = azurerm_subnet.private_endpoints.id
}

output "workload_storage_account_name" {
  description = "Name of the private storage account used by the workload."
  value       = azurerm_storage_account.workload_data.name
}

output "workload_storage_account_id" {
  description = "ARM resource ID of the private storage account for scoped access assignments."
  value       = azurerm_storage_account.workload_data.id
}

output "workload_storage_container_name" {
  description = "Name of the private workload blob container."
  value       = azurerm_storage_container.workload_data.name
}

output "blob_private_endpoint_ip" {
  description = "Private IPv4 address of the Blob endpoint for connectivity and DNS verification."
  value       = azurerm_private_endpoint.blob.private_service_connection[0].private_ip_address
}

output "workload_identity_id" {
  description = "ARM resource ID of the dedicated workload managed identity."
  value       = azurerm_user_assigned_identity.workload.id
}

output "workload_identity_client_id" {
  description = "Client ID for selecting the user-assigned managed identity during authentication."
  value       = azurerm_user_assigned_identity.workload.client_id
}

output "validation_vm_name" {
  description = "Temporary private validation VM name, or null when disabled."
  value       = var.enable_validation_vm ? azurerm_linux_virtual_machine.validation[0].name : null
}

output "validation_vm_private_ip" {
  description = "Temporary validation client private IP for network diagnostics, or null when disabled."
  value       = var.enable_validation_vm ? azurerm_network_interface.validation[0].private_ip_address : null
}

output "github_oidc_reader_client_id" {
  description = "Client ID for the optional read-only GitHub OIDC identity; null when federation is disabled. Configure locally in the GitHub environment."
  value       = var.github_oidc_repository == null ? null : azurerm_user_assigned_identity.github_oidc_reader[0].client_id
}
