terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

data "azurerm_container_app_environment" "demo" {
  name                = "cae-bloodlink-dev"
  resource_group_name = "rg-bloodlink-dev"
}

variable "web_image" {
  description = "Image BloodLink validée en recette."
  type        = string
}

resource "azurerm_container_app" "web" {
  name                         = "ca-bloodlink-web-prod"
  container_app_environment_id = data.azurerm_container_app_environment.demo.id
  resource_group_name          = "rg-bloodlink-dev"
  revision_mode                = "Single"

  template {
    min_replicas = 0
    max_replicas = 1
    container {
      name   = "bloodlink-web"
      image  = var.web_image
      cpu    = 0.25
      memory = "0.5Gi"
    }
  }

  ingress {
    external_enabled = true
    target_port      = 80
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  tags = {
    Project     = "BloodLink"
    Environment = "production-demo"
    ManagedBy   = "Terraform"
  }
}

output "web_url" {
  value = "https://${azurerm_container_app.web.ingress[0].fqdn}"
}
