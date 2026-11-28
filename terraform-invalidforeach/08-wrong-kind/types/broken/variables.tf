variable "queues" {
  type    = list(string)
  default = ["orders", "payments"]
}

variable "queue_tokens" {
  type      = map(string)
  default   = { orders = "tok-1", payments = "tok-2" }
  sensitive = true
}

variable "queue_passwords" {
  type      = map(string)
  default   = { orders = "pw-1", payments = "pw-2" }
  ephemeral = true
}

variable "shards" {
  type      = number
  default   = 2
  ephemeral = true
}
