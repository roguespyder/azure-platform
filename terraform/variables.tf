variable "location" {
  description = "Azure region."
  type        = string
  default     = "centralus"
}

variable "project_name" {
  description = "Platform resource naming prefix."
  type        = string
  default     = "roguespyder-platform"
}

variable "kubernetes_version" {
  description = "AKS Kubernetes version."
  type        = string
  default     = "1.36.6"
}

variable "system_vm_size" {
  description = "AMD64 system node VM size."
  type        = string
  default     = "Standard_D4as_v7"
}

variable "system_node_count" {
  description = "System node count."
  type        = number
  default     = 1
}

variable "enable_application_pool" {
  description = "Enable the application pool when quota permits."
  type        = bool
  default     = false
}

variable "application_vm_size" {
  description = "Application worker VM size."
  type        = string
  default     = "Standard_D2as_v7"
}

variable "application_pool_max_count" {
  description = "Maximum application worker count."
  type        = number
  default     = 3
}
