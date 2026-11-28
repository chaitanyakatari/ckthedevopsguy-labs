variable "subnet_id" {
  type = string
}

resource "terraform_data" "server" {
  input = var.subnet_id
}

output "port" {
  value = 8080
}
