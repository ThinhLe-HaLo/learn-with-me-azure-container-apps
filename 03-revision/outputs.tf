output "app_url" {
  description = "Public HTTPS URL of the Container App. The main + sidecar containers run behind this single endpoint."
  value       = "https://${azurerm_container_app.hello-world-aca.ingress[0].fqdn}"
}

output "latest_revision_name" {
  description = "Latest revision name (suffixed with revision_suffix from the template block)."
  value       = azurerm_container_app.hello-world-aca.latest_revision_name
}

output "resource_group_name" {
  value = azurerm_resource_group.aca-resource-group.name
}
