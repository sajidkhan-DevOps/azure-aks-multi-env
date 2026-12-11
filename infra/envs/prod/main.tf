# Prod: same module, bigger and with an uptime SLA.
module "platform" {
  source = "../../modules/aks-platform"

  app                = "demo"
  environment        = "prod"
  location           = "centralindia"
  tenant_id          = var.tenant_id
  name_suffix        = var.name_suffix
  sku_tier           = "Standard"
  node_vm_size       = "Standard_D4s_v5"
  node_min_count     = 2
  node_max_count     = 5
  acr_sku            = "Standard"
  log_daily_quota_gb = 5
  cicd_principal_id  = var.cicd_principal_id

  api_authorized_ip_ranges = var.api_authorized_ip_ranges
}
