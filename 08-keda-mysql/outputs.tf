output "app_url" {
  description = "Public HTTPS URL of the Container App."
  value       = "https://${azurerm_container_app.hello-world-aca.ingress[0].fqdn}"
}

output "mysql_fqdn" {
  description = "FQDN of the MySQL Flexible Server. Injected into the container as DB_HOST."
  value       = azurerm_mysql_flexible_server.mysql.fqdn
}

output "key_vault_uri" {
  description = "URI of the Key Vault holding the MySQL password secret."
  value       = azurerm_key_vault.aca-keyvault.vault_uri
}

output "resource_group_name" {
  value = azurerm_resource_group.aca-resource-group.name
}
