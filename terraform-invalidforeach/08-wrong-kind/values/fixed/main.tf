resource "terraform_data" "dlq" {
  for_each = var.dlq_queues
}

resource "terraform_data" "replica" {
  count = var.replicas
}

resource "terraform_data" "spare" {
  count = max(0, var.workers - var.reserved)
}

resource "terraform_data" "pair" {
  count = floor(var.workers / 2)
}
