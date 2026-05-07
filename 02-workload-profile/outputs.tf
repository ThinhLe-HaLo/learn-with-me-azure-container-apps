output "app_url" {
  description = "Public HTTPS URL of the Container App."
  value       = "https://${azurerm_container_app.default-aca.ingress[0].fqdn}"
}

output "workload_profile" {
  description = "Workload profile the Container App is pinned to."
  value       = azurerm_container_app.default-aca.workload_profile_name
}

output "resource_group_name" {
  value = azurerm_resource_group.aca-resource-group.name
}
