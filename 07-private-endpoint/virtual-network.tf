resource "azurerm_virtual_network" "vnet" {
  name                = var.virtual_network_name
  address_space       = [var.vnet_address_space]
  location            = var.location
  resource_group_name = azurerm_resource_group.aca-resource-group.name
}

resource "azurerm_subnet" "subnet" {
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.aca-resource-group.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = [var.subnet_address_prefix]
}

# public ip addess for  VM
resource "azurerm_public_ip" "localserver-publicip" {
  name                = "Local-Public-IP"
  resource_group_name = azurerm_resource_group.aca-resource-group.name
  location            = var.location
  allocation_method   = "Static"
}

# ============ Dedicated subnet for the Private Endpoint ============
resource "azurerm_subnet" "pe-subnet" {
  name                 = "ACA-PE-SUBNET"
  resource_group_name  = azurerm_resource_group.aca-resource-group.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]

  private_endpoint_network_policies = "Disabled"
}

# ============ Private Endpoint targeting the ACA Environment ============
resource "azurerm_private_endpoint" "aca-pe" {
  name                = "aca-private-endpoint"
  location            = var.location
  resource_group_name = azurerm_resource_group.aca-resource-group.name
  subnet_id           = azurerm_subnet.pe-subnet.id

  private_service_connection {
    name                           = "aca-psc"
    private_connection_resource_id = azurerm_container_app_environment.aca-keda-environment.id
    is_manual_connection           = false
    subresource_names              = ["managedEnvironments"]
  }
  depends_on = [azapi_resource_action.aca-disable-public]
}

output "aca_pe_private_ip" {
  description = "Private IP of the Private Endpoint — use this in /etc/hosts on the jump host."
  value       = azurerm_private_endpoint.aca-pe.private_service_connection[0].private_ip_address
}

output "aca_pe_custom_dns_configs" {
  description = "FQDNs surfaced by the Private Endpoint that need to map to the private IP."
  value       = azurerm_private_endpoint.aca-pe.custom_dns_configs
}

output "aca_app_fqdn" {
  description = "FQDN of the Container App (only resolvable from inside the VNet)."
  value       = azurerm_container_app.default-aca.ingress[0].fqdn
}
