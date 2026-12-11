resource "azurerm_resource_group" "this" {
  name     = "rg-${var.app}-${var.environment}"
  location = var.location
  tags     = local.tags
}

locals {
  tags = merge(var.tags, {
    app         = var.app
    environment = var.environment
    managed_by  = "terraform"
  })
}

resource "azurerm_log_analytics_workspace" "this" {
  name                = "log-${var.app}-${var.environment}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  daily_quota_gb      = var.log_daily_quota_gb
  tags                = local.tags
}

# Container registry. Admin user is disabled: AKS pulls images with its managed identity.
# The skipped checks below need the Premium SKU (~10x the cost of Basic). For this project
# images are scanned with Trivy in CI before they are pushed instead.
resource "azurerm_container_registry" "this" {
  #checkov:skip=CKV_AZURE_233:Zone redundancy requires Premium SKU
  #checkov:skip=CKV_AZURE_237:Dedicated data endpoints require Premium SKU
  #checkov:skip=CKV_AZURE_164:Content trust requires Premium SKU; images are scanned in CI
  #checkov:skip=CKV_AZURE_165:Single-region deployment, geo-replication not needed
  #checkov:skip=CKV_AZURE_166:Quarantine requires Premium SKU; Trivy scan gate in CI instead
  #checkov:skip=CKV_AZURE_139:Private endpoints require Premium SKU
  #checkov:skip=CKV_AZURE_167:Retention policy requires Premium SKU
  #checkov:skip=CKV_AZURE_163:Image scanning handled by Trivy in the pipeline
  name                = replace("acr${var.app}${var.environment}${var.name_suffix}", "-", "")
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  sku                 = var.acr_sku
  admin_enabled       = false
  tags                = local.tags
}

resource "azurerm_kubernetes_cluster" "this" {
  #checkov:skip=CKV_AZURE_6:Authorized IP ranges are set per environment through a required variable
  #checkov:skip=CKV_AZURE_115:Public API server restricted by authorized IP ranges and Entra ID RBAC
  #checkov:skip=CKV_AZURE_117:Platform-managed disk encryption keys are used
  #checkov:skip=CKV_AZURE_226:Burstable dev VM sizes do not support ephemeral OS disks
  #checkov:skip=CKV_AZURE_232:Single node pool to keep dev costs low
  #checkov:skip=CKV_AZURE_170:SKU tier is set per environment (Standard in prod)
  name                      = "aks-${var.app}-${var.environment}"
  location                  = azurerm_resource_group.this.location
  resource_group_name       = azurerm_resource_group.this.name
  dns_prefix                = "${var.app}-${var.environment}"
  kubernetes_version        = var.kubernetes_version
  sku_tier                  = var.sku_tier
  automatic_upgrade_channel = "patch"
  oidc_issuer_enabled       = true
  workload_identity_enabled = true
  azure_policy_enabled      = true
  local_account_disabled    = true
  tags                      = local.tags

  api_server_access_profile {
    authorized_ip_ranges = var.api_authorized_ip_ranges
  }

  default_node_pool {
    name                         = "system"
    vm_size                      = var.node_vm_size
    auto_scaling_enabled         = true
    min_count                    = var.node_min_count
    max_count                    = var.node_max_count
    os_disk_type                 = "Managed"
    max_pods                     = 50
    host_encryption_enabled      = true
    only_critical_addons_enabled = false
    temporary_name_for_rotation  = "systemtmp"

    upgrade_settings {
      max_surge = "33%"
    }
  }

  identity {
    type = "SystemAssigned"
  }

  # Cluster access through Microsoft Entra ID + Azure RBAC instead of a static kubeconfig.
  azure_active_directory_role_based_access_control {
    azure_rbac_enabled = true
    tenant_id          = var.tenant_id
  }

  network_profile {
    network_plugin    = "azure"
    network_policy    = "azure"
    load_balancer_sku = "standard"
  }

  oms_agent {
    log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id
  }

  key_vault_secrets_provider {
    secret_rotation_enabled = true
  }
}

# Let the cluster's kubelet identity pull images from ACR.
resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                            = azurerm_container_registry.this.id
  role_definition_name             = "AcrPull"
  principal_id                     = azurerm_kubernetes_cluster.this.kubelet_identity[0].object_id
  skip_service_principal_aad_check = true
}

# The deployment pipeline's identity can push images and deploy to the cluster.
resource "azurerm_role_assignment" "cicd_acr_push" {
  count = var.cicd_principal_id == null ? 0 : 1

  scope                = azurerm_container_registry.this.id
  role_definition_name = "AcrPush"
  principal_id         = var.cicd_principal_id
}

resource "azurerm_role_assignment" "cicd_aks_deploy" {
  count = var.cicd_principal_id == null ? 0 : 1

  scope                = azurerm_kubernetes_cluster.this.id
  role_definition_name = "Azure Kubernetes Service RBAC Writer"
  principal_id         = var.cicd_principal_id
}

resource "azurerm_role_assignment" "cicd_aks_user" {
  count = var.cicd_principal_id == null ? 0 : 1

  scope                = azurerm_kubernetes_cluster.this.id
  role_definition_name = "Azure Kubernetes Service Cluster User Role"
  principal_id         = var.cicd_principal_id
}
