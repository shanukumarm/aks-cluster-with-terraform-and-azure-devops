# Optional example. Remove comment markers only after reviewing capacity, zones, and cost.
# resource "azurerm_kubernetes_cluster_node_pool" "linux101" {
#   kubernetes_cluster_id = azurerm_kubernetes_cluster.aks_cluster.id
#   name                  = "linux101"
#   mode                  = "User"
#   os_type               = "Linux"
#   vm_size               = "Standard_D2as_v4"
#   zones                 = ["1", "2", "3"]
#   auto_scaling_enabled  = true
#   min_count             = 1
#   max_count             = 3
#   orchestrator_version  = var.kubernetes_version
#   os_disk_size_gb       = 30
#
#   node_labels = {
#     "nodepool-type" = "linux-nodepool"
#     "environment"   = var.environment
#     "nodepools"     = "linux"
#     "app"           = "general-apps"
#   }
#
#   tags = {
#     "nodepool-type" = "linux-nodepool"
#     "environment"   = var.environment
#     "nodepools"     = "linux"
#     "app"           = "general-apps"
#   }
# }
