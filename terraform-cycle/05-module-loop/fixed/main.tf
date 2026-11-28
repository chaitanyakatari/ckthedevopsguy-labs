locals {
  app_port = 8080
}

module "network" {
  source   = "./modules/network"
  app_port = local.app_port
}

module "app" {
  source      = "./modules/app"
  subnet_id   = module.network.subnet_id
  firewall_id = module.network.firewall_id
  port        = local.app_port
}
