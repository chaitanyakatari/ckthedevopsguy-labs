variable "release" {
  type    = string
  default = "1"
}

resource "terraform_data" "dns" {
  triggers_replace = var.release
  input            = "orders.internal -> ${terraform_data.app.output}"
}

resource "terraform_data" "app" {
  triggers_replace = var.release
  input            = "10.0.0.5"
}
