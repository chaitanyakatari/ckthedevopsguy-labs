variable "release" {
  type    = string
  default = "1"
}

resource "terraform_data" "dns" {
  triggers_replace = var.release
  input            = "orders.internal"
}

resource "terraform_data" "app" {
  triggers_replace = var.release
  input            = terraform_data.dns.output
}
