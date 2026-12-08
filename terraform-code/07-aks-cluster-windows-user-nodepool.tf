# Optional example only. A Windows profile with a protected password is required
# before adding a Windows pool; never put that password in Terraform source.
# resource "azurerm_kubernetes_cluster_node_pool" "win101" {
#   kubernetes_cluster_id = azurerm_kubernetes_cluster.aks_cluster.id
#   name                  = "win101"
#   mode                  = "User"
#   os_type               = "Windows"
#   vm_size               = "Standard_D2as_v4"
#   zones                 = ["1", "2", "3"]
#   auto_scaling_enabled  = true
#   min_count             = 1
#   max_count             = 3
#   orchestrator_version  = var.kubernetes_version
#   os_disk_size_gb       = 35
#
#   node_labels = {
#     "nodepool-type" = "windows-nodepool"
#     "environment"   = var.environment
#     "nodepools"     = "windows"
#     "app"           = "general-apps"
#   }
#
#   tags = {
#     "nodepool-type" = "windows-nodepool"
#     "environment"   = var.environment
#     "nodepools"     = "windows"
#     "app"           = "general-apps"
#   }
# }
