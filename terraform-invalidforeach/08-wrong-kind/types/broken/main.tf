resource "terraform_data" "consumer" {
  for_each = var.queues
}

resource "terraform_data" "token" {
  for_each = var.queue_tokens
}

resource "terraform_data" "queue_user" {
  for_each = var.queue_passwords
}

resource "terraform_data" "shard" {
  count = var.shards
}
