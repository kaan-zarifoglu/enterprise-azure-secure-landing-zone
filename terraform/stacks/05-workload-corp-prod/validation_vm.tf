# Optional, short-lived test client. No public IP, inbound SSH or automatic Internet egress.
resource "azurerm_network_interface" "validation" {
  count = var.enable_validation_vm ? 1 : 0

  name                = "nic-alz-corp-validation-weu"
  location            = azurerm_resource_group.workload.location
  resource_group_name = azurerm_resource_group.workload.name
  tags                = merge(var.tags, { purpose = "temporary-security-validation" })

  ip_configuration {
    name                          = "primary"
    subnet_id                     = azurerm_subnet.workload.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "validation" {
  count = var.enable_validation_vm ? 1 : 0

  name                            = "vm-alz-corp-validation-weu"
  location                        = azurerm_resource_group.workload.location
  resource_group_name             = azurerm_resource_group.workload.name
  size                            = var.validation_vm_size
  zone                            = var.validation_vm_zone
  admin_username                  = "azureuser"
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.validation[0].id]
  tags                            = merge(var.tags, { purpose = "temporary-security-validation" })

  admin_ssh_key {
    username   = "azureuser"
    public_key = trimspace(var.validation_vm_ssh_public_key)
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.workload.id]
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  # Managed boot diagnostics expose the sanitised first-boot results without SSH.
  boot_diagnostics {}

  custom_data = base64encode(templatefile("${path.module}/scripts/validate-private-storage.sh.tftpl", {
    storage_account = azurerm_storage_account.workload_data.name
    container_name  = azurerm_storage_container.workload_data.name
    private_ip      = azurerm_private_endpoint.blob.private_service_connection[0].private_ip_address
    client_id       = azurerm_user_assigned_identity.workload.client_id
  }))

  depends_on = [
    azurerm_role_assignment.workload_blob_reader,
    azurerm_subnet_network_security_group_association.workload,
    azurerm_subnet_network_security_group_association.private_endpoints,
    azurerm_monitor_diagnostic_setting.blob_security_logs
  ]
}
