variable "enabled" {
  type    = bool
  default = false
}

variable "queue_id" {
  type    = string
  default = null
}

resource "terraform_data" "alarm" {
  count = var.enabled ? 1 : 0
  input = "alarm for ${var.queue_id}"
}
