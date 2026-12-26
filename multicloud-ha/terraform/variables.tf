variable "project" {
  type    = string
  default = "mcha"
}

variable "aws_region" {
  type    = string
  default = "eu-west-2"
}

variable "azure_location" {
  type    = string
  default = "uksouth"
}

variable "azure_subscription_id" {
  type = string
}

variable "azure_vm_size" {
  type    = string
  default = "Standard_B1s"
}

variable "ssh_public_key" {
  type        = string
  description = "RSA public key for the Azure VMs"
}

variable "hosted_zone_id" {
  type        = string
  description = "Existing Route 53 public hosted zone ID"
}

variable "record_name" {
  type        = string
  description = "Hostname to create, e.g. app.example.com"
}
