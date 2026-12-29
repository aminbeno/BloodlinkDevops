variable "location" {
  description = "Azure region for the BloodLink resource group."
  type        = string
  default     = "westeurope"
}

variable "environment" {
  description = "BloodLink environment name."
  type        = string
  default     = "dev"
}
