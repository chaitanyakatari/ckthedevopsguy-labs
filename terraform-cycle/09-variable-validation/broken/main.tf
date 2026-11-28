variable "min_replicas" {
  type    = number
  default = 2

  validation {
    condition     = var.min_replicas <= var.max_replicas
    error_message = "min_replicas must not be greater than max_replicas."
  }
}

variable "max_replicas" {
  type    = number
  default = 6

  validation {
    condition     = var.max_replicas >= var.min_replicas
    error_message = "max_replicas must not be less than min_replicas."
  }
}

output "replicas" {
  value = "${var.min_replicas}-${var.max_replicas}"
}
