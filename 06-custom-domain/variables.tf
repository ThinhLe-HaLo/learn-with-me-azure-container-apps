variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "Southeast Asia"
}
# resource group setup
variable "resource_group_name" {
  description = "Name of the Azure resource group"
  type        = string
  default     = "ACA-CustomDomain-RG"
}
# aca environment setup
variable "aca_env_name" {
  description = "Name of the Azure environment"
  type        = string
  default     = "ACA-CustomDomain-ENV"
}
#log analytics workspace setup
variable "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace"
  type        = string
  default     = "ACA-CustomDomain-LOG"
}

variable "custom_domain_name" {
  description = "Custom hostname to bind to the Container App (e.g. \"app.example.com\"). Leave empty on the first apply to learn the verification token; set on the second apply once DNS records are live."
  type        = string
  default     = ""
}

variable "certificate_pfx_path" {
  description = "Local path to a PFX file containing the TLS cert that covers custom_domain_name. Empty = bind the hostname without HTTPS (good for testing the validation flow)."
  type        = string
  default     = ""
}

variable "certificate_password" {
  description = "Password for the PFX file at certificate_pfx_path. Required when certificate_pfx_path is set."
  type        = string
  sensitive   = true
  default     = ""
}