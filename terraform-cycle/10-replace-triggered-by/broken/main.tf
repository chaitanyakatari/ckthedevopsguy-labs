resource "terraform_data" "app" {
  input = "orders-api v2"

  lifecycle {
    replace_triggered_by = [terraform_data.app_config]
  }
}

resource "terraform_data" "app_config" {
  input = "APP=${terraform_data.app.output}"
}
