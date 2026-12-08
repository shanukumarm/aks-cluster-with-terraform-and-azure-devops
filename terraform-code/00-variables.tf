variable "location" {
  description = "Azure region where resources will be created"
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Base name for the environment resource group"
  type        = string
  default     = "terraform-aks"
}

variable "environment" {
  description = "Environment name used for resource names and tags"
  type        = string

  validation {
    condition     = contains(["dev", "qa"], var.environment)
    error_message = "environment must be dev or qa."
  }
}

variable "kubernetes_version" {
  description = "Pinned AKS Kubernetes minor version; review support and regional availability before upgrading"
  type        = string
  default     = "1.37"
}

variable "ssh_public_key" {
  description = "Path to the Linux node SSH public key file supplied by the deployment pipeline"
  type        = string
}

variable "aks_administrator_member_object_ids" {
  description = "Microsoft Entra user or group object IDs to add to the AKS administrator group"
  type        = set(string)

  validation {
    condition = length(var.aks_administrator_member_object_ids) > 0 && alltrue([
      for object_id in var.aks_administrator_member_object_ids :
      can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", object_id))
    ])
    error_message = "Provide at least one valid Microsoft Entra object ID through a protected pipeline variable."
  }
}
