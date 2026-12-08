resource "azurerm_kubernetes_cluster" "aks_cluster" {
  name                = "${azurerm_resource_group.aks_rg.name}-cluster"
  location            = azurerm_resource_group.aks_rg.location
  resource_group_name = azurerm_resource_group.aks_rg.name
  dns_prefix          = "${azurerm_resource_group.aks_rg.name}-cluster"
  kubernetes_version  = var.kubernetes_version
  node_resource_group = "${azurerm_resource_group.aks_rg.name}-nrg"

  default_node_pool {
    name                        = "systempool"
    vm_size                     = "Standard_D2as_v4"
    orchestrator_version        = var.kubernetes_version
    zones                       = ["1", "2", "3"]
    auto_scaling_enabled        = true
    temporary_name_for_rotation = "temppool"
    max_count                   = 3
    min_count                   = 2
    os_disk_size_gb             = 30
    type                        = "VirtualMachineScaleSets"

    node_labels = {
      "nodepool-type" = "system-nodepool"
      "environment"   = var.environment
      "nodepools"     = "linux"
      "app"           = "system-apps"
    }

    tags = {
      "nodepool-type" = "system-nodepool"
      "environment"   = var.environment
      "nodepools"     = "linux"
      "app"           = "system-apps"
    }
  }

  # Keep provisioning on the explicitly configured node pools; do not enable
  # AKS Node Auto-Provisioning for this sample.
  node_provisioning_profile {
    mode = "Manual"
  }

  identity {
    type = "SystemAssigned"
  }

  azure_policy_enabled      = true
  local_account_disabled    = true
  oidc_issuer_enabled       = true
  workload_identity_enabled = true

  oms_agent {
    log_analytics_workspace_id = azurerm_log_analytics_workspace.insights.id
  }

  role_based_access_control_enabled = true

  azure_active_directory_role_based_access_control {
    admin_group_object_ids = [azuread_group.aks_administrators.object_id]
    azure_rbac_enabled     = false
  }

  linux_profile {
    admin_username = "azureuser"

    ssh_key {
      key_data = file(var.ssh_public_key)
    }
  }

  private_cluster_enabled             = true
  private_cluster_public_fqdn_enabled = false
  private_dns_zone_id                 = "System"

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_data_plane  = "cilium"
    network_policy      = "cilium"
    load_balancer_sku   = "standard"
  }

  tags = {
    Environment = var.environment
  }
}
