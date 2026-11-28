variable "dlq_queues" {
  type    = set(string)
  default = []
}

variable "replicas" {
  type    = number
  default = 0
}

variable "workers" {
  type    = number
  default = 3
}

variable "reserved" {
  type    = number
  default = 4
}
