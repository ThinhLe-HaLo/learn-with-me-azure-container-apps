variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "Southeast Asia"
}
# resource group setup
variable "resource_group_name" {
  description = "Name of the Azure resource group"
  type        = string
  default     = "ACA-AI-RG"
}
# aca environment setup
variable "aca_env_name" {
  description = "Name of the Azure environment"
  type        = string
  default     = "ACA-AI-ENV"
}
#log analytics workspace setup
variable "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace"
  type        = string
  default     = "ACA-AI-LOG"
}