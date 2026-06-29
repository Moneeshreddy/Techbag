############################################
# AZURE VARIABLES
############################################

# 1. Azure Resource Group
variable "resource_group_name" {
  description = "Name of the Azure Resource Group"
  type        = string
  default     = "fun-space"
}

# 2. Azure Region
variable "location" {
  description = "Azure region where resources will be deployed"
  type        = string
  default     = "eastus"
}

# 3. Environment tag
variable "environment" {
  description = "Deployment environment (e.g. dev / prod)"
  type        = string
  default     = "dev"
}

# 4. Common tags for all network resources
variable "vpc_tags" {
  description = "Tags to apply to all networking resources"
  type        = map(string)
  default = {
    "Name"        = "vnet"
    "Environment" = "dev"
    "Project"     = "fun"
  }
}

# 5. VNet address space (maps AWS vpc_cidr)
variable "vnet_address_space" {
  description = "Address space for the Virtual Network"
  type        = list(string)
  default     = ["10.130.0.0/18"]
}

# 6. Public subnets prefixes (one per AZ)
variable "public_subnet_prefixes" {
  description = "List of CIDR prefixes for public subnets"
  type        = string
  default     = "10.130.1.0/20"
}

# 7. Private subnets prefixes (one per AZ)
variable "private_subnet_prefixes" {
  description = "List of CIDR prefixes for private subnets"
  type        = string
  default     = "10.130.101.0/20"
}

# 8. Availability zones (Azure zone numbers, maps AWS azs list)
variable "azs" {
  description = "List of Azure zone identifiers (e.g. 1,2,3)"
  type        = list(string)
  default     = ["1", "2"]
}

# 9. AKS cluster name (maps AWS cluster_name)
variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
  default     = "fun_machine"
}

# 10. Kubernetes version (maps AWS k8s_version)
variable "k8s_version" {
  description = "Kubernetes version for the AKS cluster"
  type        = string
  default     = "1.33"
}

# 11. Tags for AKS resources (maps AWS eks_tags)
variable "eks_tags" {
  description = "Tags to apply to AKS resources"
  type        = map(string)
  default     = {
    "cluster"                                   = "fun"
    "k8s.io/cluster-autoscaler/enabled"         = "true"
    "k8s.io/cluster-autoscaler/fun-aks"      = "owned"
  }
}

# 12.–14. Node pool scaling (maps AWS node_desired_size, node_min_size, node_max_size)
variable "node_desired_size" {
  description = "Desired number of nodes in the default node pool"
  type        = number
  default     = 1
}
variable "node_min_size" {
  description = "Minimum number of nodes in the default node pool"
  type        = number
  default     = 1
}
variable "node_max_size" {
  description = "Maximum number of nodes in the default node pool"
  type        = number
  default     = 30
}

# 15. VM sizes for node pools (maps AWS node_instance_types)
variable "node_instance_types" {
  description = "List of VM sizes to use for AKS node pools"
  type        = list(string)
  default     = ["Standard_E8ads_v5"]
}

# 16.–17. SSH and admin user for Linux VMs
variable "admin_username" {
  description = "Admin username for Linux nodes"
  type        = string
  default     = "adminRiseIQ"
}
variable "ssh_public_key" {
  description = "SSH public key data for node access"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

# 18.–19. Key Vault & CMK settings (maps AWS kms_key_name & kms_tags)
#variable "kv_name" {
#  description = "Name of the Azure Key Vault"
#  type        = string
#  default     = "kv-dev"
#}
#variable "kv_key_name" {
#  description = "Name of the customer-managed key in Key Vault"
#  type        = string
#  default     = "cmk-key"
#}
#variable "disk_encryption_set_name" {
#  description = "Name for the Disk Encryption Set"
#  type        = string
#  default     = "des-dev"
#}
#