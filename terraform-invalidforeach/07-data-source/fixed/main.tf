variable "hosts" {
  type    = list(string)
  default = ["orders-1", "orders-2"]
}

resource "local_file" "hosts" {
  filename = "${path.module}/out/hosts.txt"
  content  = "${join("\n", var.hosts)}\n"
}

resource "terraform_data" "health_check" {
  count = length(var.hosts)
  input = "check host ${var.hosts[count.index]}"
}
