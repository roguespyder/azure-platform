data "azurerm_client_config" "current" {}

locals {
  tags = {
    project     = "roguespyder-azure-platform"
    environment = "development"
    managed_by  = "terraform"
    owner       = "roguespyder"
  }
}

resource "azurerm_resource_group" "platform" {
  name     = "rg-${var.project_name}"
  location = var.location
  tags     = local.tags
}

resource "azurerm_kubernetes_cluster" "platform" {
  name                = "aks-${var.project_name}"
  location            = azurerm_resource_group.platform.location
  resource_group_name = azurerm_resource_group.platform.name
  node_resource_group = "rg-${var.project_name}-nodes"

  dns_prefix         = var.project_name
  kubernetes_version = var.kubernetes_version
  sku_tier           = "Free"

  role_based_access_control_enabled = true
  local_account_disabled            = true

  oidc_issuer_enabled       = true
  workload_identity_enabled = true

  default_node_pool {
    name                 = "system"
    vm_size              = var.system_vm_size
    node_count           = var.system_node_count
    auto_scaling_enabled = false

    os_disk_type    = "Managed"
    os_disk_size_gb = 64
    os_sku          = "Ubuntu"
    max_pods        = 30
  }

  identity {
    type = "SystemAssigned"
  }

  azure_active_directory_role_based_access_control {
    tenant_id          = data.azurerm_client_config.current.tenant_id
    azure_rbac_enabled = true
  }

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    load_balancer_sku   = "standard"
    outbound_type       = "loadBalancer"

    pod_cidr       = "10.244.0.0/16"
    service_cidr   = "10.96.0.0/16"
    dns_service_ip = "10.96.0.10"
  }

  tags = local.tags
}

resource "azurerm_kubernetes_cluster_node_pool" "application" {
  count = var.enable_application_pool ? 1 : 0

  name                  = "apps"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.platform.id
  vm_size               = var.application_vm_size
  mode                  = "User"

  auto_scaling_enabled = true
  node_count           = 0
  min_count            = 0
  max_count            = var.application_pool_max_count

  os_disk_type    = "Managed"
  os_disk_size_gb = 64
  os_sku          = "Ubuntu"
  max_pods        = 30

  node_labels = {
    workload = "application"
  }

  lifecycle {
    ignore_changes = [node_count]
  }

  tags = local.tags
}

resource "azurerm_role_assignment" "operator_admin" {
  scope                = azurerm_kubernetes_cluster.platform.id
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = data.azurerm_client_config.current.object_id
}
