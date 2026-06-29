############################################
# outputs.tf
############################################

# Azure tenancy
output "subscription_id" {
  description = "Azure Subscription ID"
  value       = data.azurerm_subscription.current.subscription_id
}

output "tenant_id" {
  description = "Azure Tenant ID"
  value       = data.azurerm_client_config.current.tenant_id
}

# Resource Group
output "resource_group_name" {
  description = "Name of the Resource Group"
  value       = azurerm_resource_group.rg.name
}

output "resource_group_location" {
  description = "Location of the Resource Group"
  value       = azurerm_resource_group.rg.location
}

# Networking
output "vnet_id" {
  description = "Virtual Network ID"
  value       = azurerm_virtual_network.main.id
}

output "public_subnet_id" {
  description = "Public Subnet ID"
  value       = azurerm_subnet.public.id
}

output "private_subnet_id" {
  description = "Private Subnet ID"
  value       = azurerm_subnet.private.id
}

output "nat_public_ip_id" {
  description = "NAT Gateway Public IP ID"
  value       = azurerm_public_ip.nat.id
}

output "nat_gateway_id" {
  description = "NAT Gateway ID"
  value       = azurerm_nat_gateway.nat.id
}

output "public_route_table_id" {
  description = "Public Route Table ID"
  value       = azurerm_route_table.public_rt.id
}

output "network_security_group_id" {
  description = "Network Security Group ID"
  value       = azurerm_network_security_group.cluster_nsg.id
}

# AKS
output "aks_cluster_name" {
  description = "AKS Cluster Name"
  value       = azurerm_kubernetes_cluster.aks.name
}

output "aks_cluster_id" {
  description = "AKS Cluster Resource ID"
  value       = azurerm_kubernetes_cluster.aks.id
}

output "aks_kube_admin_config" {
  description = "Admin kubeconfig (base64-encoded)"
  value       = azurerm_kubernetes_cluster.aks.kube_admin_config[0].raw_kube_config
  sensitive   = true
}

output "aks_kube_config" {
  description = "User kubeconfig (base64-encoded)"
  value       = azurerm_kubernetes_cluster.aks.kube_config[0].raw_kube_config
  sensitive   = true
}

output "aks_managed_identity_principal_id" {
  description = "Principal ID of the AKS system-assigned managed identity"
  value       = azurerm_kubernetes_cluster.aks.identity[0].principal_id
}

# Storage (File share)
output "storage_account_name" {
  description = "Storage Account Name for file share"
  value       = azurerm_storage_account.files.name
}

output "storage_account_file_endpoint" {
  description = "Primary File service endpoint"
  value       = azurerm_storage_account.files.primary_file_endpoint
}

output "fileshare_id" {
  description = "Storage Share Resource ID"
  value       = azurerm_storage_share.fileshare.id
}
