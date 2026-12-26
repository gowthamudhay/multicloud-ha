output "app_url" {
  value = "http://${var.record_name}"
}

output "aws_endpoint" {
  value = module.aws.fqdn
}

output "azure_endpoint" {
  value = module.azure.fqdn
}

output "aws_asg_name" {
  value = module.aws.asg_name
}
