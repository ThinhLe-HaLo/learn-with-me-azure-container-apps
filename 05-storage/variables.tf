variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "Southeast Asia"
}
# resource group setup
variable "resource_group_name" {
  description = "Name of the Azure resource group"
  type        = string
  default     = "ACA-STORAGE-RG"
}
# aca environment setup
variable "aca_env_name" {
  description = "Name of the Azure environment"
  type        = string
  default     = "ACA-STORAGE-ENV"
}
#log analytics workspace setup
variable "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace"
  type        = string
  default     = "ACA-STORAGE-LOG"
}

variable "storage_account_name" {
  description = "Globally unique Azure Storage Account name (3-24 lowercase alphanumeric)."
  type        = string
  default     = "acastorage17041110"
}

variable "container_name" {
  description = "Name of the blob container created inside the storage account."
  type        = string
  default     = "uploads"
}

variable "storage_allowed_ips" {
  description = "Public IPs/CIDRs allowed to access the storage account directly. Default empty = ACA's managed identity is the only path in."
  type        = list(string)
  default     = []
}