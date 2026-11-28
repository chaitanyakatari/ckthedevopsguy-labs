variable "shards" {
  type    = number
  default = 3
}

resource "terraform_data" "worker" {
  count = var.shards
  input = "worker-${count.index}"
}
