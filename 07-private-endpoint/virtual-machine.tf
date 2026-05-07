resource "azurerm_network_interface" "localvm-nic" {
  name                = "localvm-nic"
  location            = var.location
  resource_group_name = azurerm_resource_group.aca-resource-group.name
  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.localserver-publicip.id
  }
}
resource "azurerm_network_security_group" "nsg" {
  name                = "jumphost-nsg"
  location            = var.location
  resource_group_name = azurerm_resource_group.aca-resource-group.name

  # One Allow rule per CIDR in var.allowed_admin_cidrs (default empty = no inbound access).
  # SSH (22) only. Tighten or remove to your liking.
  dynamic "security_rule" {
    for_each = { for idx, cidr in var.allowed_admin_cidrs : idx => cidr }
    content {
      name                       = "allow-ssh-${security_rule.key}"
      priority                   = 100 + tonumber(security_rule.key)
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefix      = security_rule.value
      destination_address_prefix = "*"
    }
  }
}
resource "azurerm_subnet_network_security_group_association" "nsg-associate" {
  subnet_id                 = azurerm_subnet.subnet.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

resource "azurerm_linux_virtual_machine" "webservervm" {
  name                            = "web-server"
  resource_group_name             = azurerm_resource_group.aca-resource-group.name
  location                        = var.location
  size                            = "Standard_D2_v3"
  admin_username                  = "adminuser"
  admin_password                  = var.vm_admin_password
  disable_password_authentication = false
  network_interface_ids = [
    azurerm_network_interface.localvm-nic.id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}

