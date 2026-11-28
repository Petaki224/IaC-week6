# Proxmox

variable "pm_endpoint" {
  type    = string
  default = "https://192.168.1.32:8006/"
}

variable "pm_api_token" {
  description = "uit github secret PM_API_TOKEN"
  type        = string
  sensitive   = true
}

variable "pm_ssh_private_key_file" {
  type    = string
  default = "~/.ssh/homelab"
}

variable "node_name" {
  type    = string
  default = "pve1"
}

variable "proxmox_vms" {
  type    = list(string)
  default = ["wp-1", "wp-2"]
}

variable "proxmox_ssh_public_key_file" {
  type    = string
  default = "~/.ssh/homelab.pub"
}

# Azure

variable "resource_group_name" {
  description = "bestaande resource group"
  type        = string
  default     = "rg-iac"
}

variable "azure_ssh_key_name" {
  description = "ssh key in azure"
  type        = string
  default     = "azure"
}

variable "azure_vms" {
  type    = list(string)
  default = ["db-1", "vm-2"]
}

variable "azure_vm_size" {
  type    = string
  default = "Standard_D2s_v5"
}

variable "home_cidr" {
  description = "mijn thuis ip, komt uit de pipeline"
  type        = string
}

# Beide

variable "vm_user" {
  type    = string
  default = "iac"
}
