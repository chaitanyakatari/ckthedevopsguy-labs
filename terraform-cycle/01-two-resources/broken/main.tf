resource "terraform_data" "db" {
  input = {
    host         = "db.orders.internal"
    allowed_from = terraform_data.app.output.name
  }
}

resource "terraform_data" "app" {
  input = {
    name    = "orders-api"
    db_host = terraform_data.db.output.host
  }
}
