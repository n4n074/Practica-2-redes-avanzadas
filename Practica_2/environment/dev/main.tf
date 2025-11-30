#configuramos el terraform y el proveedor docker
terraform {
  required_providers {
    docker ={
        source = "kreuzwerker/docker"
        version = "~> 3.0"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

#Recurso de red docker
resource "docker_network" "app_network" {
  #Nombre de la red usando variables
  name = "${var.environment}-${var.network_name}"
}

#Incluimos el modulo de almacenamiento
module "storage" {
    source = "../../modules/storage"
    network_name = docker_network.app_network.name
    environment = var.environment
    minio_port = var.minio_port
    minio_console_port = var.minio_console_port
    minio_user = var.minio_user
    minio_password = var.minio_password
}

#Incluimos el modulo de base de datos
module "database" {
    source = "../../modules/database"
    network_name = docker_network.app_network.name
    environment = var.environment
    db_name = var.db_name
    db_user = var.db_user
    db_password = var.db_password
    db_port = var.db_port
    
    
}



module "web_app" {
    source = "../../modules/web-app"
    
    environment = var.environment
    app_instances = var.app_instances
    app_port = var.app_port
    db_host = module.database.db_host
    db_port = module.database.db_port
    db_name = var.db_name
    db_user = var.db_user
    db_password = var.db_password
    redis_host = ""
    redis_port = 0
    minio_endpoint = module.storage.minio_endpoint
    minio_user = var.minio_user
    minio_password = var.minio_password
    minio_public_port = var.minio_port
    network_name = docker_network.app_network.name
    lb_host = "${var.environment}-load-balancer"
    lb_port = var.lb_port
    depends_on = [module.database, module.storage]
}

#Incluimos el modulo de load balancer
module "load_balancer" {
  source = "../../modules/load-balancer"
  environment = var.environment
  lb_port = var.lb_port
  app_ports = module.web_app.app_ports
  network_name = docker_network.app_network.name
  

  depends_on = [module.web_app]
}

module "monitoring" {
  source = "../../modules/monitoring"

  environment = var.environment
  prometheus_port = var.prometheus_port
  grafana_port = var.grafana_port
  grafana_user = var.grafana_user
  grafana_password = var.grafana_password
  web_app_targets = [
    "host.docker.internal:8000",
    "host.docker.internal:8001",
  ]
  network_name = docker_network.app_network.name
  app_ports = module.web_app.app_ports
  
  depends_on = [ module.web_app ]
  
}

