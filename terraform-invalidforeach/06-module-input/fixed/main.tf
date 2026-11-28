resource "random_pet" "queue" {
  prefix = "orders"
}

module "alerts" {
  source   = "./modules/alerts"
  enabled  = true
  queue_id = random_pet.queue.id
}
