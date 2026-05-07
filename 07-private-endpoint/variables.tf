variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "Southeast Asia"
}
# resource group setup
variable "resource_group_name" {
  description = "Name of the Azure resource group"
  type        = string
  default     = "ACA-PE-RG"
}
# aca environment setup
variable "aca_env_name" {
  description = "Name of the Azure environment"
  type        = string
  default     = "ACA-PE-ENV"
}
#log analytics workspace setup
variable "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace"
  type        = string
  default     = "ACA-PE-LOG"
}
#virtual network setup
variable "virtual_network_name" {
  description = "Name of the virtual network"
  type        = string
  default     = "ACA-VNET"
}
variable "subnet_name" {
  description = "Name of the subnet"
  type        = string
  default     = "ACA-SUBNET"
}
variable "vnet_address_space" {
  description = "Address space of the virtual network"
  type        = string
  default     = "10.0.0.0/16"
}
variable "subnet_address_prefix" {
  description = "Address prefix of the subnet"
  type        = string
  default     = "10.0.0.0/24"
}

variable "vm_admin_password" {
  description = "Admin password for the jump-host VM. Required; provide via terraform.tfvars or TF_VAR_vm_admin_password."
  type        = string
  sensitive   = true
}

variable "allowed_admin_cidrs" {
  type        = list(string)
  description = "CIDR ranges allowed inbound SSH (port 22) on the jump-host NSG. Default empty = locked down. Add your own IP, e.g. [\"203.0.113.4/32\"]."
  default     = []
}
