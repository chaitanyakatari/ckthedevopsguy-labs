resource "random_integer" "shards" {
  min = 2
  max = 4
}

resource "terraform_data" "worker" {
  count = random_integer.shards.result
  input = "worker-${count.index}"
}
