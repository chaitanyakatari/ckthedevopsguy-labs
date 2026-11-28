module "queues" {
  source = "../../modules/queues"
  names  = ["orders", "payments"]
}

resource "terraform_data" "consumer" {
  for_each = module.queues.ids_by_name
  input    = each.value
}
