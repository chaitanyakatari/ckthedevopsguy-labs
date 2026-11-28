variable "hosts" {
  type    = list(string)
  default = ["orders-1", "orders-2"]
}

resource "local_file" "hosts" {
  filename = "${path.module}/out/hosts.txt"
  content  = "${join("\n", var.hosts)}\n"
}

data "local_file" "hosts" {
  filename = local_file.hosts.filename
}

resource "terraform_data" "health_check" {
  count = length(split("\n", trimspace(data.local_file.hosts.content)))
  input = "check host ${count.index}"
}
