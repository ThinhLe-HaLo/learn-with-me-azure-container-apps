output "app_url" {
  description = "Default ACA-issued public HTTPS URL of the Container App. Use this for sanity checks before a custom domain is bound."
  value       = "https://${azurerm_container_app.hello-world-aca.ingress[0].fqdn}"
}

output "default_fqdn" {
  description = "Default FQDN of the Container App. Use this as the CNAME target at your DNS provider."
  value       = azurerm_container_app.hello-world-aca.ingress[0].fqdn
}

output "custom_domain_verification_id" {
  description = "Token to publish as the asuid.<your-subdomain> TXT record at your DNS provider before binding a custom domain."
  value       = azurerm_container_app.hello-world-aca.custom_domain_verification_id
}

output "custom_domain_url" {
  description = "Custom-domain HTTPS URL, populated only when var.custom_domain_name is set."
  value       = var.custom_domain_name != "" ? "https://${var.custom_domain_name}" : null
}

output "resource_group_name" {
  value = azurerm_resource_group.aca-resource-group.name
}
