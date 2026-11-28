locals {
  base_tags = {
    env  = "prod"
    team = "orders"
  }
  name        = "orders-${local.common_tags["env"]}"
  common_tags = merge(local.base_tags, { Name = local.name })
}

output "tags" {
  value = local.common_tags
}
