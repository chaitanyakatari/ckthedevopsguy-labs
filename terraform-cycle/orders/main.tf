resource "terraform_data" "db" {
  input = {
    host = "db.orders.internal"
    port = 5432
  }
}

resource "terraform_data" "app" {
  input = {
    name    = "orders-api"
    db_host = terraform_data.db.output.host
  }
}

resource "local_file" "app_config" {
  filename = "${path.module}/out/app.env"
  content  = "DB_HOST=${terraform_data.app.output.db_host}\n"
}
