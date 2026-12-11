variable "subscription_id" {
  description = "Target Azure subscription."
  type        = string
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID."
  type        = string
}

variable "name_suffix" {
  description = "Short unique suffix for globally unique names (ACR)."
  type        = string
}

variable "cicd_principal_id" {
  description = "Object ID of the GitHub Actions identity."
  type        = string
  default     = null
}

variable "api_authorized_ip_ranges" {
  description = "IP ranges allowed to reach the AKS API (your office/VPN IP)."
  type        = list(string)
}
