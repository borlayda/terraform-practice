module "web_service_1" {
  source       = "./modules/web_service"
  service_name = "user"
  backend_dir  = "${var.service_dir}/web_service_1/backend"
  frontend_dir = "${var.service_dir}/web_service_1/frontend"
}

module "web_service_2" {
  source       = "./modules/web_service"
  service_name = "note"
  backend_dir  = "${var.service_dir}/web_service_2/backend"
  frontend_dir = "${var.service_dir}/web_service_2/frontend"
}