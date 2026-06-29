data "azurerm_client_config" "current" {}
data "azurerm_subscription" "current" {}
############################################
# RESOURCE GROUP
############################################
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.vpc_tags
}

############################################
# VIRTUAL NETWORK + SUBNETS
############################################
resource "azurerm_virtual_network" "main" {
  name                = "${var.environment}-vnet"
  address_space       = var.vnet_address_space
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = var.vpc_tags
}

# Public subnets
resource "azurerm_subnet" "public" {
  name                = "${var.environment}-public-subnet"
  resource_group_name = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [var.public_subnet_prefixes]
  service_endpoints    = ["Microsoft.Storage"]
}

# Private subnets (delegated to AKS)
resource "azurerm_subnet" "private" {
  name                = "${var.environment}-private-subnet"
  resource_group_name = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [var.private_subnet_prefixes]

  delegation {
    name = "aks-delegation"
    service_delegation {
      name = "Microsoft.ContainerService/managedClusters"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/action",
        "Microsoft.Network/virtualNetworks/subnets/join/action",
      ]
    }
  }
}

############################################
# NAT GATEWAY (for private OUTBOUND)
############################################
resource "azurerm_public_ip" "nat" {
  name                = "${var.environment}-nat-pip"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  ip_version          = "IPv4"
  sku                 = "Standard"
  tags                = var.vpc_tags
}

resource "azurerm_nat_gateway" "nat" {
  name                  = "${var.environment}-nat"
  location              = azurerm_resource_group.rg.location
  resource_group_name   = azurerm_resource_group.rg.name
  sku_name              = "Standard"
  idle_timeout_in_minutes = 10
  zones                   = azurerm_public_ip.nat.zones
  tags                  = var.vpc_tags
}

resource "azurerm_nat_gateway_public_ip_association" "nat_pubip_associate" {
  nat_gateway_id       = azurerm_nat_gateway.nat.id
  public_ip_address_id = azurerm_public_ip.nat.id
}

resource "azurerm_subnet_nat_gateway_association" "nat_subnet_associate" {
  subnet_id      = azurerm_subnet.private.id
  nat_gateway_id = azurerm_nat_gateway.nat.id
}
############################################
# ROUTE TABLE for PUBLIC (Internet GW)
############################################
resource "azurerm_route_table" "public_rt" {
  name                = "${var.environment}-public-rt"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = var.vpc_tags
}

resource "azurerm_route" "public_default" {
  name                   = "default-route"
  resource_group_name    = azurerm_resource_group.rg.name
  route_table_name       = azurerm_route_table.public_rt.name
  address_prefix         = "0.0.0.0/0"
  next_hop_type          = "Internet"
}

resource "azurerm_subnet_route_table_association" "public_assoc" {
  for_each       = azurerm_subnet.public
  subnet_id      = each.value.id
  route_table_id = azurerm_route_table.public_rt.id
}

############################################
# NETWORK SECURITY GROUP (SG equivalent)
############################################
resource "azurerm_network_security_group" "cluster_nsg" {
  name                = "${var.cluster_name}-nsg"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  security_rule {
    name                       = "Allow-HTTP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-HTTPS"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-NFS-2049"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_address_prefix      = var.vnet_address_space[0]
    source_port_range          = "*"
    destination_address_prefix = var.vnet_address_space[0]
    destination_port_range     = "2049"
  }

  security_rule {
    name                       = "Allow-8501"
    priority                   = 130
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_address_prefix      = var.vnet_address_space[0]
    source_port_range          = "*"
    destination_address_prefix = var.vnet_address_space[0]
    destination_port_range     = "8501"
  }

  security_rule {
    name                       = "Allow-8000"
    priority                   = 140
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_address_prefix      = var.vnet_address_space[0]
    source_port_range          = "*"
    destination_address_prefix = var.vnet_address_space[0]
    destination_port_range     = "8000"
  }

  tags = var.vpc_tags
}

# apply NSG to all subnets
resource "azurerm_subnet_network_security_group_association" "public_nsg" {
  subnet_id                 = azurerm_subnet.public.id
  network_security_group_id = azurerm_network_security_group.cluster_nsg.id
}

resource "azurerm_subnet_network_security_group_association" "private_nsg" {
  subnet_id                 = azurerm_subnet.private.id
  network_security_group_id = azurerm_network_security_group.cluster_nsg.id
}


############################################
# KEY VAULT + CMK + DISK ENCRYPTION SET
############################################
#resource "azurerm_key_vault" "kv" {
#  name                        = var.kv_name
#  location                    = azurerm_resource_group.rg.location
#  resource_group_name         = azurerm_resource_group.rg.name
#  tenant_id                   = data.azurerm_client_config.current.tenant_id
#  soft_delete_enabled         = true
#  purge_protection_enabled    = false
#  sku_name                    = "standard"
#
#  access_policy {
#    tenant_id = data.azurerm_client_config.current.tenant_id
#    object_id = data.azurerm_client_config.current.object_id
#    key_permissions   = ["get","list","create","delete","encrypt","decrypt","wrapKey","unwrapKey"]
#    secret_permissions= ["get","list","set","delete"]
#  }
#}
#
#resource "azurerm_key_vault_key" "cmk" {
#  name         = var.kv_key_name
#  key_vault_id = azurerm_key_vault.kv.id
#  key_type     = "RSA"
#  key_size     = 2048
#  key_opts     = ["decrypt","encrypt","wrapKey","unwrapKey"]
#}
#
#resource "azurerm_disk_encryption_set" "des" {
#  name                = var.disk_encryption_set_name
#  location            = azurerm_resource_group.rg.location
#  resource_group_name = azurerm_resource_group.rg.name
#  key_vault_key_id    = azurerm_key_vault_key.cmk.id
#
#  identity {
#    type = "SystemAssigned"
#  }
#}

## grant DES identity access to unwrapKey/encrypt
#resource "azurerm_role_assignment" "des_kv_access" {
#  scope                = azurerm_key_vault_key.cmk.id
#  role_definition_name = "Key Vault Crypto Service Encryption User"
#  principal_id         = azurerm_disk_encryption_set.des.identity[0].principal_id
#}

############################################
# AKS CLUSTER + NODE POOLS
############################################
resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.cluster_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  dns_prefix          = var.cluster_name
  kubernetes_version  = var.k8s_version

  role_based_access_control_enabled = true

  identity {
    type = "SystemAssigned"
  }

  default_node_pool {
    name                = "core"
    vm_size             = element(var.node_instance_types, 0)
    vnet_subnet_id      = values(azurerm_subnet.private)[0].id
    node_labels         = { core = "fun" }
    node_count          = var.node_desired_size
    min_count           = var.node_min_size
    max_count           = var.node_max_size
    enable_auto_scaling = true
    type                   = "VirtualMachineScaleSets"

    # enable customer-managed disk encryption
#    enable_node_public_ip = false
    max_pods              = 110
    os_disk_type     = "Ephemeral"
    os_disk_size_gb  = 128
    orchestrator_version  = var.k8s_version
#    disk_encryption_set_id = azurerm_disk_encryption_set.des.id
  }

  network_profile {
    network_plugin    = "azure"
    network_policy    = "azure"
    load_balancer_sku = "Standard"
    outbound_type     = "userDefinedRouting"
  }

  storage_profile {
    blob_driver_enabled = true
    disk_driver_enabled = true
    snapshot_controller_enabled = true
    file_driver_enabled = true
  }

  linux_profile {
    admin_username = var.admin_username

    ssh_key {
      key_data = var.ssh_public_key
    }
  }

  lifecycle {
    ignore_changes = [
      tags,
      default_node_pool.0.node_count,
    ]
  }
  tags = var.eks_tags
}



resource "azurerm_kubernetes_cluster_node_pool" "extra_pools" {
  name                   = "pool_${var.cluster_name}"
  kubernetes_cluster_id  = azurerm_kubernetes_cluster.aks.id
  vm_size                = each.value
  node_count             = var.node_desired_size
  min_count              = var.node_min_size
  max_count              = var.node_max_size
  enable_auto_scaling    = true
  vnet_subnet_id         = azurerm_subnet.private.id
  node_labels            = { core = "fun" }
}

# Assign permissions to the system-assigned managed identity at the resource group level
resource "azurerm_role_assignment" "contributor_main" {
  principal_id         = azurerm_kubernetes_cluster.aks.identity[0].principal_id
  role_definition_name = "Contributor"
  scope                = "/subscriptions/${data.azurerm_subscription.current.subscription_id}/resourceGroups/${var.resource_group_name}"

  depends_on = [
    azurerm_kubernetes_cluster.aks,
    data.azurerm_subscription.current
  ]
}

# Assign permissions to the system-assigned managed identity at the storage account.
resource "azurerm_role_assignment" "storage_account_main" {
  principal_id         = azurerm_kubernetes_cluster.aks.identity[0].principal_id
  role_definition_name = "Storage Account Contributor"
  scope                = "/subscriptions/${data.azurerm_subscription.current.subscription_id}/resourceGroups/${var.resource_group_name}"

  depends_on = [
    azurerm_kubernetes_cluster.aks,
    data.azurerm_subscription.current
  ]
}

# Assign Storage Account Key Operator Service Role to allow key access
resource "azurerm_role_assignment" "storage_account_key_operator" {
  principal_id         = azurerm_kubernetes_cluster.aks.identity[0].principal_id
  role_definition_name = "Storage Account Key Operator Service Role"
  scope                = "/subscriptions/${data.azurerm_subscription.current.subscription_id}/resourceGroups/${var.resource_group_name}"

  depends_on = [
    azurerm_kubernetes_cluster.aks,
    data.azurerm_subscription.current
  ]
}

############################################
# FILE SHARE (EFS equivalent)
############################################
resource "azurerm_storage_account" "files" {
  name                     = lower("${var.environment}filesacct")
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "ZRS"
  account_kind             = "StorageV2"
  is_hns_enabled           = true
  https_traffic_only_enabled = true
  tags                     = var.vpc_tags
}

resource "azurerm_storage_share" "fileshare" {
  name                 = "${var.environment}-fileshare"
  storage_account_name = azurerm_storage_account.files.name
  quota                = 5120
}

