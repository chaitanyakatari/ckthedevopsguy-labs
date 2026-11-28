resource "random_pet" "queue" {
  prefix = "orders"
}

resource "terraform_data" "alarm" {
  count = random_pet.queue.id != "" ? 1 : 0
  input = "alarm for ${random_pet.queue.id}"
}
