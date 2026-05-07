output "vm_public_ip" {
  description = "Public IP of the jump-host VM. SSH here to test reaching the ACA app over the Private Endpoint."
  value       = azurerm_public_ip.localserver-publicip.ip_address
}

output "ssh_command" {
  description = "SSH connection string for the jump host."
  value       = "ssh adminuser@${azurerm_public_ip.localserver-publicip.ip_address}"
}

output "etc_hosts_line" {
  description = "Line to add to /etc/hosts on the jump host so the app FQDN resolves to the Private Endpoint IP."
  value       = "${azurerm_private_endpoint.aca-pe.private_service_connection[0].private_ip_address} ${azurerm_container_app.default-aca.ingress[0].fqdn}"
}

output "resource_group_name" {
  value = azurerm_resource_group.aca-resource-group.name
}
