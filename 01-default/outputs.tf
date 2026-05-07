output "app_url" {
  description = "Public HTTPS URL of the Container App."
  value       = "https://${azurerm_container_app.default-aca.ingress[0].fqdn}"
}

output "resource_group_name" {
  description = "Resource group containing all created resources."
  value       = azurerm_resource_group.aca-resource-group.name
}
