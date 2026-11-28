resource "terraform_data" "dlq" {
  for_each = var.dlq_queues
}

resource "terraform_data" "replica" {
  count = var.replicas
}

resource "terraform_data" "spare" {
  count = var.workers - var.reserved
}

resource "terraform_data" "pair" {
  count = var.workers / 2
}
