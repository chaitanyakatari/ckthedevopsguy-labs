variable "names" {
  type = set(string)
}

resource "random_pet" "queue" {
  for_each = var.names
  prefix   = each.key
}

output "ids" {
  value = [for q in random_pet.queue : q.id]
}

output "ids_by_name" {
  value = { for name, q in random_pet.queue : name => q.id }
}
