resource "random_pet" "queue" {
  for_each = var.queues
  prefix   = each.key
}

resource "terraform_data" "consumer" {
  for_each = random_pet.queue
  input    = each.value.id
}

resource "terraform_data" "worker" {
  count = var.worker_count
  input = "worker-${count.index}"
}
