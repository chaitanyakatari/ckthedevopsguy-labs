resource "random_pet" "queue" {
  for_each = toset(["orders", "payments"])
  prefix   = each.key
}

resource "terraform_data" "consumer" {
  for_each = { for name, q in random_pet.queue : name => q.id }
  input    = each.value
}
