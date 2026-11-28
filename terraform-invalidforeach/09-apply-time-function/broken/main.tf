variable "queues" {
  type    = set(string)
  default = ["orders", "payments"]
}

resource "terraform_data" "consumer" {
  for_each = toset([for q in var.queues : "${q}-${uuid()}"])
}

resource "terraform_data" "monthly_report" {
  count = formatdate("DD", timestamp()) == "01" ? 1 : 0
}
