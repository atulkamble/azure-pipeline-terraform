variable "location" {
  type        = string
  description = "Azure region for resources"
  default     = "eastus"
}

variable "resource_group_name" {
  type        = string
  description = "Name of the Resource Group to create"
  default     = "rg-terraform-sample"
}

variable "tags" {
  type        = map(string)
  description = "Common resource tags"
  default = {
    environment = "dev"
    managedBy   = "terraform"
  }
}
