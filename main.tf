# We strongly recommend using the required_providers block to set the
# Azure Provider source and version being used
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "=4.1.0"
    }
  }
  backend "azurerm" {
      resource_group_name  = "terraRG"
      storage_account_name = "tfstate6jsjd"
      container_name       = "tfstate"
      key                  = "terraform.tfstate"
  }
}

# Configure the Microsoft Azure Provider
provider "azurerm" {
  subscription_id                 = "a04825d9-281a-49c9-8fe3-abf56af51e15"
  resource_provider_registrations = "none" # This is only required when the User, Service Principal, or Identity running Terraform lacks the permissions to register Azure Resource Providers.
  features {}
}


resource "azurerm_resource_group" "terraRG" {
  name     = "terraRG"
  location = "Poland Central"
  tags = {
    environment = "dev"
  }
}

resource "azurerm_virtual_network" "basenet" {
  name                = "basenet"
  resource_group_name = azurerm_resource_group.terraRG.name
  location            = azurerm_resource_group.terraRG.location
  address_space       = ["10.123.0.0/16"]


  tags = {
    environment = "dev"
  }
}