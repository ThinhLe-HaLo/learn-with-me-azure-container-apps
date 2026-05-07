output "app_url" {
  description = "Public HTTPS URL of the Container App."
  value       = "https://${azurerm_container_app.hello-world-aca.ingress[0].fqdn}"
}

output "storage_account_name" {
  value = azurerm_storage_account.storage.name
}

output "storage_blob_endpoint" {
  description = "Primary blob endpoint (also injected into the container as STORAGE_ACCOUNT_URL)."
  value       = azurerm_storage_account.storage.primary_blob_endpoint
}

output "container_name" {
  value = azurerm_storage_container.example.name
}

output "resource_group_name" {
  value = azurerm_resource_group.aca-resource-group.name
}
