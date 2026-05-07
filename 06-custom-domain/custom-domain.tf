# =============================================================================
# Custom domain binding (optional, two-step apply).
#
# Step 1 — leave var.custom_domain_name empty, run `terraform apply`. Read:
#           terraform output -raw default_fqdn                  (CNAME target)
#           terraform output -raw custom_domain_verification_id (asuid TXT)
#
# Step 2 — at your DNS provider:
#           CNAME  app                <default_fqdn>
#           TXT    asuid.app          <custom_domain_verification_id>
#         Then re-run `terraform apply` with var.custom_domain_name set.
#
# Optional — provide a PFX cert (BYO) for HTTPS by setting certificate_pfx_path
# and certificate_password. With both empty the binding is created without TLS,
# which is enough to demonstrate the validation flow.
# =============================================================================

locals {
  bind_certificate = var.custom_domain_name != "" && var.certificate_pfx_path != ""
}

resource "azurerm_container_app_environment_certificate" "custom_cert" {
  count                        = local.bind_certificate ? 1 : 0
  name                         = "custom-cert"
  container_app_environment_id = azurerm_container_app_environment.aca-environment.id
  certificate_blob_base64      = filebase64(var.certificate_pfx_path)
  certificate_password         = var.certificate_password
}

resource "azurerm_container_app_custom_domain" "custom" {
  count                                    = var.custom_domain_name != "" ? 1 : 0
  name                                     = var.custom_domain_name
  container_app_id                         = azurerm_container_app.hello-world-aca.id
  container_app_environment_certificate_id = local.bind_certificate ? azurerm_container_app_environment_certificate.custom_cert[0].id : null
  certificate_binding_type                 = local.bind_certificate ? "SniEnabled" : "Disabled"
}
