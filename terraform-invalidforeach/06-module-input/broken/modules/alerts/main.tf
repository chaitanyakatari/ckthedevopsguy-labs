variable "queue_id" {
  type    = string
  default = null
}

resource "terraform_data" "alarm" {
  count = var.queue_id == null ? 0 : 1
  input = "alarm for ${var.queue_id}"
}
