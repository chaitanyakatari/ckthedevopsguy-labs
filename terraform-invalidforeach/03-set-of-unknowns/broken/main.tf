resource "random_pet" "queue" {
  for_each = toset(["orders", "payments"])
  prefix   = each.key
}

resource "terraform_data" "consumer" {
  for_each = toset([for q in random_pet.queue : q.id])
  input    = each.key
}
