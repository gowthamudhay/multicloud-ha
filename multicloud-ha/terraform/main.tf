locals {
  app_b64 = base64encode(file("${path.module}/../app/app.py"))

  endpoints = {
    aws   = module.aws.fqdn
    azure = module.azure.fqdn
  }
}

module "aws" {
  source  = "./modules/aws"
  project = var.project
  user_data = templatefile("${path.module}/templates/startup.sh.tftpl", {
    app_b64 = local.app_b64
    cloud   = "aws"
  })
}

module "azure" {
  source         = "./modules/azure"
  project        = var.project
  location       = var.azure_location
  vm_size        = var.azure_vm_size
  ssh_public_key = var.ssh_public_key
  user_data = templatefile("${path.module}/templates/startup.sh.tftpl", {
    app_b64 = local.app_b64
    cloud   = "azure"
  })
}

resource "aws_route53_health_check" "this" {
  for_each          = toset(["aws", "azure"])
  fqdn              = local.endpoints[each.key]
  type              = "HTTP"
  port              = 80
  resource_path     = "/health"
  request_interval  = 10
  failure_threshold = 3

  tags = {
    Name = "${var.project}-${each.key}"
  }
}

resource "aws_route53_record" "this" {
  for_each        = toset(["aws", "azure"])
  zone_id         = var.hosted_zone_id
  name            = var.record_name
  type            = "CNAME"
  ttl             = 30
  records         = [local.endpoints[each.key]]
  set_identifier  = each.key
  health_check_id = aws_route53_health_check.this[each.key].id

  weighted_routing_policy {
    weight = 50
  }
}
