resource "terraform_data" "consumer" {
  for_each = toset(var.queues)
}

resource "terraform_data" "token" {
  for_each = toset(nonsensitive(keys(var.queue_tokens)))
}

resource "terraform_data" "queue_user" {
  for_each = toset(var.queues)
}

resource "terraform_data" "shard" {
  count = var.shards
}
