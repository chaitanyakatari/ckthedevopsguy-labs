variable "app_port" {
  type = number
}

resource "terraform_data" "subnet" {
  input = "subnet-orders"
}

resource "terraform_data" "firewall" {
  input = "allow tcp/${var.app_port}"
}

output "subnet_id" {
  value = terraform_data.subnet.output
}

output "firewall_id" {
  value = terraform_data.firewall.id
}
