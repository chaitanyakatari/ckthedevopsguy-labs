variable "dlq_queues" {
  type    = set(string)
  default = null
}

variable "replicas" {
  type    = number
  default = null
}

variable "workers" {
  type    = number
  default = 3
}

variable "reserved" {
  type    = number
  default = 4
}
