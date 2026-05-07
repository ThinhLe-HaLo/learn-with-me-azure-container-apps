output "app_url" {
  description = "Public HTTPS URL of the Container App."
  value       = "https://${azurerm_container_app.hello-world-aca.ingress[0].fqdn}"
}

output "app_insights_connection_string" {
  description = "Application Insights connection string injected into the container as APPLICATIONINSIGHTS_CONNECTION_STRING."
  value       = azurerm_application_insights.aca_app_insights.connection_string
  sensitive   = true
}

output "app_insights_instrumentation_key" {
  description = "Legacy instrumentation key (prefer the connection string above)."
  value       = azurerm_application_insights.aca_app_insights.instrumentation_key
  sensitive   = true
}

output "resource_group_name" {
  value = azurerm_resource_group.aca-resource-group.name
}
