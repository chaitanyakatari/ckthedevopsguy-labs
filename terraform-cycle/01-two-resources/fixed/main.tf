locals {
  app_name = "orders-api"
}

resource "terraform_data" "db" {
  input = {
    host         = "db.orders.internal"
    allowed_from = local.app_name
  }
}

resource "terraform_data" "app" {
  input = {
    name    = local.app_name
    db_host = terraform_data.db.output.host
  }
}
