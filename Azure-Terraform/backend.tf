terraform {
  backend "azurerm" {
    resource_group_name  = "terraform-state-rg"
    storage_account_name = "tfstatexxxxx"           # Replace with your storage account name
    container_name      = "tfstate"
    key                 = "terraform.tfstate"
  }
}