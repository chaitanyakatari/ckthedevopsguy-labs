module "network" {
  source   = "../modules/network"
  app_port = module.app.port
}

module "app" {
  source    = "../modules/app"
  subnet_id = module.network.subnet_id

  depends_on = [module.network]
}
