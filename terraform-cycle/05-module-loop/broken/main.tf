module "network" {
  source   = "./modules/network"
  app_port = module.app.port
}

module "app" {
  source      = "./modules/app"
  subnet_id   = module.network.subnet_id
  firewall_id = module.network.firewall_id
}
