# Configuramos Terraform y el proveedor Docker
terraform {
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

# Recurso de red Docker
resource "docker_network" "app_network" {
  name = "${var.environment}-app-network"
}

# ============ MÓDULO DE BASE DE DATOS ============
module "database" {
  source = "../../modules/database"

  environment = var.environment
  db_port = var.db_port
  db_name = var.db_name
  db_user = var.db_user
  db_password = var.db_password
  network_name = docker_network.app_network.name
}

# ============ MÓDULO DE CACHÉ (REDIS) ============
module "cache" {
  source = "../../modules/cache"

  environment = var.environment
  redis_port = var.redis_port
  network_name = docker_network.app_network.name
}

# ============ MÓDULO DE ALMACENAMIENTO (MinIO) ============
module "storage" {
  source = "../../modules/storage"

  environment = var.environment
  minio_port = var.minio_port
  minio_user = var.minio_user
  minio_console_port = var.minio_console_port
  minio_password = var.minio_password
  network_name = docker_network.app_network.name
}

# ============ MÓDULO DE APLICACIÓN WEB (3 INSTANCIAS) ============
module "web_app" {
  source = "../../modules/web-app"

  environment = var.environment
  app_instances = var.app_instances
  app_port = var.app_port
  lb_host = "${var.environment}-load-balancer"
  lb_port = var.lb_port
  db_host = module.database.db_host
  db_port = module.database.db_port
  db_name = var.db_name
  db_user = var.db_user
  db_password = var.db_password
  redis_host = module.cache.redis_host
  redis_port = module.cache.redis_port
  minio_endpoint = module.storage.minio_endpoint
  minio_user = var.minio_user
  minio_password = var.minio_password
  minio_public_port = var.minio_port
  network_name = docker_network.app_network.name

  depends_on = [
    module.database,
    module.cache,
    module.storage
  ]
}

# ============ MÓDULO DE LOAD BALANCER ============
module "load_balancer" {
  source = "../../modules/load-balancer"
  environment = var.environment
  lb_port = var.lb_port
  app_ports = module.web_app.app_ports
  network_name = docker_network.app_network.name
  

  depends_on = [module.web_app]
}

# ============ MÓDULO DE MONITORIZACIÓN ============
module "monitoring" {
  source = "../../modules/monitoring"

  environment = var.environment
  prometheus_port = var.prometheus_port
  grafana_port = var.grafana_port
  grafana_user = var.grafana_user
  grafana_password = var.grafana_password
  web_app_targets = [
    "host.docker.internal:8100",
    "host.docker.internal:8101",
    "host.docker.internal:8102"
  ]
  network_name = docker_network.app_network.name
  app_ports = module.web_app.app_ports
  
  depends_on = [ module.web_app ]
  
}


