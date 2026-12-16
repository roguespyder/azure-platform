output "resource_group_name" {
  value = azurerm_resource_group.platform.name
}

output "cluster_name" {
  value = azurerm_kubernetes_cluster.platform.name
}

output "cluster_id" {
  value = azurerm_kubernetes_cluster.platform.id
}

output "node_resource_group" {
  value = azurerm_kubernetes_cluster.platform.node_resource_group
}

output "oidc_issuer_url" {
  value = azurerm_kubernetes_cluster.platform.oidc_issuer_url
}

output "location" {
  value = azurerm_resource_group.platform.location
}
