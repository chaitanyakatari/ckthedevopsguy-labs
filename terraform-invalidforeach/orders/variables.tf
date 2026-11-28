variable "queues" {
  type    = set(string)
  default = ["orders", "payments"]
}

variable "worker_count" {
  type    = number
  default = 3
}
