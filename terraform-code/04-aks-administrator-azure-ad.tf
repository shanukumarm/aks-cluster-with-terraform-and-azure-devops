# Create an Entra group and manage its membership through explicit object IDs.
resource "azuread_group" "aks_administrators" {
  display_name     = "${azurerm_resource_group.aks_rg.name}-cluster-admin"
  description      = "AKS administrators for ${azurerm_resource_group.aks_rg.name}"
  security_enabled = true
}

resource "azuread_group_member" "aks_administrators" {
  for_each         = var.aks_administrator_member_object_ids
  group_object_id  = azuread_group.aks_administrators.object_id
  member_object_id = each.value
}

