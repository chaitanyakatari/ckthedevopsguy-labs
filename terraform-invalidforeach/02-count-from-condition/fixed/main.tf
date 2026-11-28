variable "enable_alarm" {
  type    = bool
  default = true
}

resource "random_pet" "queue" {
  prefix = "orders"
}

resource "terraform_data" "alarm" {
  count = var.enable_alarm ? 1 : 0
  input = "alarm for ${random_pet.queue.id}"
}
