variable "subnet_id" {
  type = string
}

variable "firewall_id" {
  type = string
}

resource "terraform_data" "server" {
  input = {
    subnet   = var.subnet_id
    firewall = var.firewall_id
    port     = 8080
  }
}

output "port" {
  value = terraform_data.server.output.port
}
