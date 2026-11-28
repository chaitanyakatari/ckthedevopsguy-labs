variable "subnet_id" {
  type = string
}

variable "firewall_id" {
  type = string
}

variable "port" {
  type = number
}

resource "terraform_data" "server" {
  input = {
    subnet   = var.subnet_id
    firewall = var.firewall_id
    port     = var.port
  }
}
