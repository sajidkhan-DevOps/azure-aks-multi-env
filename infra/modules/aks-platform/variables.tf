variable "app" {
  description = "Application name used in resource names."
  type        = string
}

variable "environment" {
  description = "Environment name: dev or prod."
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be dev or prod."
  }
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "tenant_id" {
  description = "Microsoft Entra tenant used for cluster RBAC."
  type        = string
}

variable "name_suffix" {
  description = "Short random suffix so the ACR name is globally unique."
  type        = string
}

variable "kubernetes_version" {
  description = "AKS version. null = latest supported."
  type        = string
  default     = null
}

variable "sku_tier" {
  description = "AKS tier: Free for dev, Standard (uptime SLA) for prod."
  type        = string
  default     = "Free"
}

variable "node_vm_size" {
  description = "VM size of the system node pool."
  type        = string
}

variable "node_min_count" {
  description = "Minimum nodes for the autoscaler."
  type        = number
}

variable "node_max_count" {
  description = "Maximum nodes for the autoscaler."
  type        = number
}

variable "api_authorized_ip_ranges" {
  description = "Public IP ranges allowed to reach the Kubernetes API server."
  type        = list(string)
}

variable "acr_sku" {
  description = "Container registry tier."
  type        = string
  default     = "Basic"
}

variable "log_daily_quota_gb" {
  description = "Daily cap on Log Analytics ingestion."
  type        = number
  default     = 1
}

variable "cicd_principal_id" {
  description = "Object ID of the pipeline identity. Gets AcrPush and deploy rights on the cluster."
  type        = string
  default     = null
}

variable "tags" {
  description = "Extra tags."
  type        = map(string)
  default     = {}
}
