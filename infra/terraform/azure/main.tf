resource "azurerm_resource_group" "bloodlink" {
  name     = "rg-bloodlink-${var.environment}"
  location = var.location

  tags = {
    Project     = "BloodLink"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
