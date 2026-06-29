terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.97.1"
    }
  }
}
# Configure Azure Provider
provider "azurerm" {
  features {}
  
  subscription_id = ""
  tenant_id       = ""
  client_id       = ""
  client_secret   = ""
}

# Get current Azure client configuration
data "azurerm_client_config" "current" {}