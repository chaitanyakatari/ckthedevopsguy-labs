variable "queues" {
  type    = set(string)
  default = ["orders", "payments"]
}

resource "random_uuid" "consumer" {
  for_each = var.queues
}

resource "terraform_data" "consumer" {
  for_each = var.queues
  input    = "${each.key}-${random_uuid.consumer[each.key].result}"
}

resource "terraform_data" "monthly_report" {
  count = formatdate("DD", plantimestamp()) == "01" ? 1 : 0
}
