resource "azurerm_container_app_environment" "demo" {
  name                = "cae-bloodlink-dev"
  location            = azurerm_resource_group.bloodlink.location
  resource_group_name = azurerm_resource_group.bloodlink.name

  tags = {
    Project   = "BloodLink"
    ManagedBy = "Terraform"
  }
}

resource "azurerm_container_app" "web" {
  name                         = "ca-bloodlink-web"
  container_app_environment_id = azurerm_container_app_environment.demo.id
  resource_group_name          = azurerm_resource_group.bloodlink.name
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
    Project   = "BloodLink"
    ManagedBy = "Terraform"
  }
}

variable "web_image" {
  description = "Public BloodLink web image for the Azure demonstration."
  type        = string
  default     = "ghcr.io/aminbeno/bloodlink-web:devops-ci"
}

output "web_url" {
  value = "https://${azurerm_container_app.web.ingress[0].fqdn}"
}
