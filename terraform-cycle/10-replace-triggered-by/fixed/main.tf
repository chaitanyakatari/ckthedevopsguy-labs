locals {
  app_version = "orders-api v2"
}

resource "terraform_data" "app" {
  input = local.app_version

  lifecycle {
    replace_triggered_by = [terraform_data.app_config]
  }
}

resource "terraform_data" "app_config" {
  input = "APP=${local.app_version}"
}
