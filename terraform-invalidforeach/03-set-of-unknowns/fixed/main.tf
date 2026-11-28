resource "random_pet" "queue" {
  for_each = toset(["orders", "payments"])
  prefix   = each.key
}

resource "terraform_data" "consumer" {
  for_each = random_pet.queue
  input    = each.value.id
}
