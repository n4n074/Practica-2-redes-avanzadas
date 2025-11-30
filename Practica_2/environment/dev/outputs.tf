
output "environment_name" {
    value = var.environment
  
}

output "network_id" {
  value = docker_network.app_network.id
}

output "network_name" {
  value = docker_network.app_network.name
}

output "minio_endpoint" {
  
  value = module.storage.minio_endpoint
}

output "minio_port" {
  value = module.storage.minio_port
}

output "minio_console_url" {
  value = module.storage.minio_console_url
}

output "db_host" {
  value = module.database.db_host
}
output "db_port" {
  value = module.database.db_port
}
output "db_name" {
  value = module.database.db_name
}




output "web_app_ports" {
  value = module.web_app.app_ports
}

output "web_app_urls" {
  value = module.web_app.app_urls
}

output "load_balancer_url" {
  
  value = module.load_balancer.load_balancer_url
}

output "prometheus_url" {
  
  value = module.monitoring.prometheus_url
}

output "grafana_url" {
  
  value = module.monitoring.grafana_url
}