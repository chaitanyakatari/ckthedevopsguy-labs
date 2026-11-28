module "queues" {
  source = "../../modules/queues"
  names  = ["orders", "payments"]
}

resource "terraform_data" "consumer" {
  for_each = toset(module.queues.ids)
  input    = each.key
}
