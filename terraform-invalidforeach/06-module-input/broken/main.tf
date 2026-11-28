resource "random_pet" "queue" {
  prefix = "orders"
}

module "alerts" {
  source   = "./modules/alerts"
  queue_id = random_pet.queue.id
}
