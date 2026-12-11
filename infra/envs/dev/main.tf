# Dev: smallest setup that still behaves like prod. Free AKS tier, 1-2 small nodes.
module "platform" {
  source = "../../modules/aks-platform"

  app               = "demo"
  environment       = "dev"
  location          = "centralindia"
  tenant_id         = var.tenant_id
  name_suffix       = var.name_suffix
  sku_tier          = "Free"
  node_vm_size      = "Standard_B2s"
  node_min_count    = 1
  node_max_count    = 2
  acr_sku           = "Basic"
  cicd_principal_id = var.cicd_principal_id

  api_authorized_ip_ranges = var.api_authorized_ip_ranges
}
